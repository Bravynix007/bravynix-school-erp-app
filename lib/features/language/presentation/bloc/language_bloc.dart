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
class LanguageBloc extends Bloc<LanguageEvent, LanguageState> {
  new(this._language, this._choice, this._repository)
    : super(LanguageState(language: _language.value, offered: _language.offered)) {
    on<LanguageStarted>(_onStarted);
    on<LanguagePicked>(_onPicked);
    on<LanguageSignedIn>(_onSignedIn);
    on<LanguageRestored>(_onRestored);
    on<LanguageChosen>(_onChosen);
  }

  final AppLanguage _language;
  final LanguageChoiceStore _choice;
  final LanguageRepository _repository;

  /// Picked on the sign-in screen since the last sign-in, so it is what the person wants their account to hold.
  bool _picked = false;

  /// Something newer than the phone's memory has spoken, which must not be undone by it.
  bool _decided = false;

  Future<void> _onStarted(LanguageStarted event, Emitter<LanguageState> emit) async {
    final remembered = await _choice.read();
    if (remembered == null || _decided) return;
    _language.use(remembered);
    emit(_shown());
  }

  Future<void> _onPicked(LanguagePicked event, Emitter<LanguageState> emit) async {
    _picked = true;
    await _show(event.language, emit);
  }

  Future<void> _onSignedIn(LanguageSignedIn event, Emitter<LanguageState> emit) async {
    _decided = true;
    final shown = _language.value;
    // An account nobody has chosen a language for holds English. It takes what the person saw while signing in, as it
    // takes a language they picked there; otherwise the account's own choice stands.
    final keepShown = shown != event.account && (_picked || event.account == 'en');
    _picked = false;
    if (!keepShown) {
      await _show(event.account, emit);
      return;
    }
    try {
      await _repository.save(shown);
      await _choice.write(shown);
    } on ApiFailure {
      // The app stays in the language on screen; the next start follows the account.
    }
  }

  Future<void> _onRestored(LanguageRestored event, Emitter<LanguageState> emit) async {
    _decided = true;
    await _show(event.account, emit);
  }

  Future<void> _onChosen(LanguageChosen event, Emitter<LanguageState> emit) async {
    if (state.saving || event.language == _language.value) return;
    _decided = true;
    emit(LanguageState(language: _language.value, offered: _language.offered, saving: true));
    try {
      await _repository.save(event.language);
    } on ApiFailure catch (failure) {
      emit(LanguageState(language: _language.value, offered: _language.offered, failure: failure));
      return;
    }
    await _show(event.language, emit);
  }

  /// Shows [language], or English where the app has no texts in it, and remembers one it has.
  Future<void> _show(String language, Emitter<LanguageState> emit) async {
    _language.use(language);
    emit(_shown());
    if (_language.value == language) await _choice.write(language);
  }

  LanguageState _shown() => LanguageState(language: _language.value, offered: _language.offered);
}
