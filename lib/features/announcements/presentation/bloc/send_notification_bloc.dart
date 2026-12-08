import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/validation/field_problems.dart';
import 'package:bravynix_school_erp/features/announcements/domain/announcement.dart';
import 'package:bravynix_school_erp/features/announcements/domain/announcements_repository.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institution.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

/// One student or one teacher a message is written to, from their profile ("Notify Diya").
class NotifyTarget extends Equatable {
  const new student({required this.id, required this.name}) : audience = AudienceType.student;

  const new staffMember({required this.id, required this.name}) : audience = AudienceType.staffMember;

  final AudienceType audience;
  final String id;
  final String name;

  @override
  List<Object?> get props => [audience, id, name];
}

/// What the form offers the sender (ANN-02): the audiences, the Institutions an Owner or an Admin picks from, and the
/// sections a teacher picks from.
class SendOptions extends Equatable {
  const new({
    this.audiences = const [],
    this.institutions = const [],
    this.allInstitutions = false,
    this.sections = const [],
  });

  final List<AudienceType> audiences;
  final List<InstitutionSummary> institutions;

  /// An Owner may name every Institution at once.
  final bool allInstitutions;
  final List<SectionChoice> sections;

  @override
  List<Object?> get props => [audiences, institutions, allInstitutions, sections];
}

sealed class SendNotificationEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the form, and Try again.
final class SendNotificationStarted extends SendNotificationEvent {
  const new();
}

final class SendNotificationSubmitted extends SendNotificationEvent {
  const new(this.draft);

  final AnnouncementDraft draft;

  @override
  List<Object?> get props => [draft];
}

sealed class SendNotificationState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class SendNotificationLoading extends SendNotificationState {
  const new();
}

class SendNotificationLoadFailed extends SendNotificationState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The form is open. [failure] is why the last send was refused.
class SendNotificationEditing extends SendNotificationState {
  const new(this.options, {this.sending = false, this.failure});

  final SendOptions options;
  final bool sending;
  final ApiFailure? failure;

  @override
  List<Object?> get props => [options, sending, failure];
}

class SendNotificationSent extends SendNotificationState {
  const new(this.sent);

  final SentAnnouncement sent;

  @override
  List<Object?> get props => [sent];
}

/// Sends an announcement (ANN-01) from the Notifications screen, or a message to one student or teacher ([target]).
/// A send goes with an idempotency key that is kept while the same message is tried again (an answer lost on the way), so
/// the people are told once; a message changed since is another message and gets a new key.
class SendNotificationBloc extends Bloc<SendNotificationEvent, SendNotificationState> {
  new(this._announcements, this._institutions, this._sections, {this.target, String Function()? newKey})
    : _newKey = newKey ?? const Uuid().v4,
      super(const SendNotificationLoading()) {
    on<SendNotificationStarted>(_onStarted);
    on<SendNotificationSubmitted>(_onSubmitted);
  }

  final AnnouncementsRepository _announcements;
  final InstitutionsRepository _institutions;
  final SectionOptionsSource _sections;
  final NotifyTarget? target;
  final String Function() _newKey;

  AnnouncementDraft? _tried;
  late String _key;

  Future<void> _onStarted(SendNotificationStarted event, Emitter<SendNotificationState> emit) async {
    emit(const SendNotificationLoading());
    // A message to one person has nothing to choose.
    if (target != null) {
      emit(const SendNotificationEditing(SendOptions()));
      return;
    }
    try {
      final audiences = await _announcements.audiences();
      final chosen = [
        for (final type in audiences.audienceTypes)
          if (type.isChosen) type,
      ];
      if (chosen.contains(AudienceType.section)) {
        // A teacher sends to the sections they lead or teach, in their home Institution.
        final home = audiences.institutionIds.firstOrNull;
        final options = home == null ? null : await _sections.read(home);
        emit(
          SendNotificationEditing(
            SendOptions(
              audiences: chosen,
              sections: [
                for (final section in options?.sections ?? const <SectionChoice>[])
                  if (audiences.sectionIds.contains(section.id)) section,
              ],
            ),
          ),
        );
        return;
      }
      final all = await _institutions.institutions();
      emit(
        SendNotificationEditing(
          SendOptions(
            audiences: chosen,
            allInstitutions: audiences.allInstitutions,
            institutions: [
              for (final institution in all)
                if (audiences.institutionIds.contains(institution.id)) institution,
            ],
          ),
        ),
      );
    } on ApiFailure catch (failure) {
      emit(SendNotificationLoadFailed(failure));
    }
  }

  Future<void> _onSubmitted(SendNotificationSubmitted event, Emitter<SendNotificationState> emit) async {
    if (state case final SendNotificationEditing editing when !editing.sending) {
      final draft = event.draft.trimmed;
      final problems = FieldProblems()
        ..requireText('title', draft.title)
        ..requireText('body', draft.body);
      if (draft.audience == AudienceType.section) problems.requireChoice('targetSectionId', draft.sectionId);
      if (problems.failure case final failure?) {
        emit(SendNotificationEditing(editing.options, failure: failure));
        return;
      }
      if (draft != _tried) {
        _tried = draft;
        _key = _newKey();
      }
      emit(SendNotificationEditing(editing.options, sending: true));
      try {
        emit(SendNotificationSent(await _announcements.send(draft, idempotencyKey: _key)));
      } on ApiFailure catch (failure) {
        emit(SendNotificationEditing(editing.options, failure: failure));
      }
    }
  }
}
