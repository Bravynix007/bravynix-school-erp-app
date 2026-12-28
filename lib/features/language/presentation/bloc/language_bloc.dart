import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/l10n/app_language.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/storage/language_choice_store.dart';
import 'package:bravynix_school_erp/features/language/domain/language_repository.dart';
import 'package:equatable/equatable.dart';

sealed class LanguageEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The app opened: show the language shown last.
final class LanguageStarted extends LanguageEvent {
  const new();
}

/// Chosen on the sign-in screen, before there is an account to save it to.
final class LanguagePicked extends LanguageEvent {
  const new(this.language);

  final String language;

  @override
  List<Object?> get props => [language];
}

/// The person has just signed in; [account] is the language their account holds.
final class LanguageSignedIn extends LanguageEvent {
  const new(this.account);

  final String account;

  @override
  List<Object?> get props => [account];
}

/// A stored session was restored; [account] is the language the account holds.
final class LanguageRestored extends LanguageEvent {
  const new(this.account);

  final String account;

  @override
  List<Object?> get props => [account];
}

/// Chosen on Profile: saved to the account first, then shown.
final class LanguageChosen extends LanguageEvent {
  const new(this.language);

  final String language;

  @override
  List<Object?> get props => [language];
}

final class LanguageState extends Equatable {
  const new({required this.language, required this.offered, this.saving = false, this.failure});

  /// The language the app is showing.
  final String language;

  /// The languages to choose from, by code, each with the name it gives itself.
  final Map<String, String> offered;
  final bool saving;

  /// Why the last choice on Profile could not be saved.
  final ApiFailure? failure;

  /// With one language there is nothing to choose, so no screen offers it.
  bool get offersChoice => offered.length > 1;

  @override
  List<Object?> get props => [language, offered, saving, failure];
}

/// The app's language, above the router: the sign-in screen and Profile choose it, and the account keeps it.
///
/// Events are handled one at a time, in the order they happen: a choice made while an earlier one is still being saved
/// waits for it, so the screens, the account and the phone's memory all end on the last one. [LanguageStarted] is added
/// when the bloc is made, so the memory is read before anything newer is heard.
class LanguageBloc extends Bloc<LanguageEvent, LanguageState> {
  new(this._language, this._choice, this._repository)
    : super(LanguageState(language: _language.value, offered: _language.offered)) {
    on<LanguageEvent>(
      (event, emit) => switch (event) {
        LanguageStarted() => _onStarted(emit),
        LanguagePicked(:final language) => _onPicked(language, emit),
        LanguageSignedIn(:final account) => _onSignedIn(account, emit),
        LanguageRestored(:final account) => _onRestored(account, emit),
        LanguageChosen(:final language) => _onChosen(language, emit),
      },
      transformer: (events, handle) => events.asyncExpand(handle),
    );
  }

  final AppLanguage _language;
  final LanguageChoiceStore _choice;
  final LanguageRepository _repository;

  /// What the account of the signed-in person holds, which is not what the screens show where a save failed or the
  /// app has no texts in it.
  String? _account;

  /// Picked on the sign-in screen since the last sign-in, so it is what the person wants their account to hold.
  bool _picked = false;

  Future<void> _onStarted(Emitter<LanguageState> emit) async {
    final remembered = await _choice.read();
    if (remembered == null) return;
    _language.use(remembered);
    emit(_shown());
  }

  Future<void> _onPicked(String language, Emitter<LanguageState> emit) async {
    _picked = true;
    await _show(language, emit);
  }

  Future<void> _onSignedIn(String account, Emitter<LanguageState> emit) async {
    _account = account;
    final shown = _language.value;
    // An account nobody has chosen a language for holds English. It takes what the person saw while signing in, as it
    // takes a language they picked there; otherwise the account's own choice stands.
    final keepShown = shown != account && (_picked || account == 'en');
    _picked = false;
    if (!keepShown) {
      await _show(account, emit);
      return;
    }
    try {
      await _save(shown, emit);
    } on ApiFailure {
      // The app stays in the language on screen; the next start follows the account.
      emit(_shown());
      return;
    }
    await _show(shown, emit);
  }

  Future<void> _onRestored(String account, Emitter<LanguageState> emit) async {
    _account = account;
    await _show(account, emit);
  }

  Future<void> _onChosen(String language, Emitter<LanguageState> emit) async {
    if (language != _account) {
      try {
        await _save(language, emit);
      } on ApiFailure catch (failure) {
        emit(LanguageState(language: _language.value, offered: _language.offered, failure: failure));
        return;
      }
    }
    await _show(language, emit);
  }

  /// Saves [language] to the account, with the screens told that it is under way. Throws `ApiFailure`.
  Future<void> _save(String language, Emitter<LanguageState> emit) async {
    emit(LanguageState(language: _language.value, offered: _language.offered, saving: true));
    await _repository.save(language);
    _account = language;
  }

  /// Shows [language], or English where the app has no texts in it, and remembers one it has.
  Future<void> _show(String language, Emitter<LanguageState> emit) async {
    _language.use(language);
    emit(_shown());
    if (_language.value == language) await _choice.write(language);
  }

  LanguageState _shown() => LanguageState(language: _language.value, offered: _language.offered);
}
