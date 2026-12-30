import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/device/phone_settings.dart';
import 'package:bravynix_school_erp/core/storage/speaker_choice_store.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/voice/speech_recognizer.dart';
import 'package:bravynix_school_erp/core/voice/speech_synthesizer.dart';
import 'package:bravynix_school_erp/core/widgets/app_icon_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/choice_chip_group.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat_repository.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_lesson.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/bloc/ai_chat_bloc.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/bloc/ai_voice_bloc.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/view/ai_chat_error_text.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/view/ai_lesson_view.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/view/ai_report_sheet.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/children/presentation/bloc/active_child_bloc.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// "Chat Buddy": today's talk with the assistant about the child chosen on the home (API design 10.23a, 10.24). The
/// answer is written out as it arrives. A new key per child starts the chat again for that child.
class AiChatPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) =>
          AiVoiceBloc(getIt<SpeechRecognizer>(), getIt<SpeechSynthesizer>(), getIt<SpeakerChoiceStore>())
            ..add(const AiVoiceStarted()),
      child: Scaffold(
        body: Column(
          children: [
            AppTopBar(
              title: l10n.aiChatTitle,
              onBack: () => context.pop(),
              backTooltip: l10n.back,
              actions: const [_SpeakerButton()],
            ),
            Expanded(
              child: BlocBuilder<ActiveChildBloc, ActiveChildState>(
                builder: (context, child) => child is ActiveChildReady
                    ? BlocProvider(
                        key: ValueKey(child.selected.studentId),
                        create: (_) =>
                            AiChatBloc(getIt<AiChatRepository>(), child.selected.studentId)..add(const AiChatStarted()),
                        child: _Chat(child: child.selected),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Turns the spoken answers off and on; the phone remembers which.
class _SpeakerButton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final on = context.select<AiVoiceBloc, bool>((bloc) => bloc.state.speakerOn);
    return AppIconButton(
      key: const Key('aiChat.speaker'),
      icon: on ? Icons.volume_up_outlined : Icons.volume_off_outlined,
      tooltip: on ? l10n.aiVoiceSpeakerOff : l10n.aiVoiceSpeakerOn,
      onPressed: () => context.read<AiVoiceBloc>().add(const AiVoiceSpeakerToggled()),
    );
  }
}

class _Chat extends StatelessWidget {
  const new({required this.child});

  final LinkedChild child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<AiChatBloc, AiChatState>(
      // An answer that has just come is read aloud; the messages read when the chat opens are not.
      listenWhen: (before, now) =>
          before is AiChatReady && now is AiChatReady && now.messages.length > before.messages.length,
      listener: (context, state) {
        final messages = (state as AiChatReady).messages;
        if (messages.last.sender == AiSender.assistant) {
          final message = messages.last;
          final words = canDrawLesson(message.parts) ? message.parts.map(spokenOf).join('\n') : message.content;
          context.read<AiVoiceBloc>().add(AiVoiceAnswered(words));
        }
      },
      child: BlocBuilder<AiChatBloc, AiChatState>(
        builder: (context, state) => switch (state) {
          AiChatLoading() => Padding(
            padding: const EdgeInsets.all(AppSpacing.screenMargin),
            child: SkeletonCards(semanticLabel: l10n.loading, heights: const [64, 96, 64]),
          ),
          AiChatFailed(:final failure) when failure.isNetwork => StatePanel.offline(
            key: const Key('aiChat.failed'),
            title: aiChatErrorText(l10n, failure),
            actionLabel: l10n.retry,
            onAction: () => context.read<AiChatBloc>().add(const AiChatStarted()),
          ),
          AiChatFailed(:final failure) => StatePanel.error(
            key: const Key('aiChat.failed'),
            title: aiChatErrorText(l10n, failure),
            actionLabel: aiChatCanRetry(failure) ? l10n.retry : null,
            onAction: aiChatCanRetry(failure) ? () => context.read<AiChatBloc>().add(const AiChatStarted()) : null,
          ),
          AiChatReady() => _Conversation(child: child, ready: state),
        },
      ),
    );
  }
}

class _Conversation extends StatefulWidget {
  const new({required this.child, required this.ready});

  final LinkedChild child;
  final AiChatReady ready;

  @override
  State<_Conversation> createState() => _ConversationState();
}

class _ConversationState extends State<_Conversation> {
  final _input = TextEditingController();

  /// The messages that were there when the screen opened: they are not announced again.
  late final Set<String> _earlier = {for (final message in widget.ready.messages) message.id};

  /// The snackbar of a question that could not go out: it goes when the next question is sent.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _unsent;

  @override
  void initState() {
    super.initState();
    _input.addListener(_onInputChanged);
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  /// The first words written or heard close the suggestions.
  void _onInputChanged() {
    final state = context.read<AiChatBloc>().state;
    if (_input.text.isNotEmpty && state is AiChatReady && state.suggestionsOpen) {
      context.read<AiChatBloc>().add(const AiChatTypingStarted());
    }
  }

  /// A question that could not go out for want of a network is said in a snackbar, not in the chat, and goes back in
  /// the box to be sent again.
  void _onUnsent(BuildContext context, AiChatReady state) {
    if (_input.text.isEmpty) {
      final question = state.failedQuestion!;
      _input.value = TextEditingValue(
        text: question,
        selection: TextSelection.collapsed(offset: question.length),
      );
    }
    final l10n = AppLocalizations.of(context);
    _unsent = AppSnackbar.show(
      context,
      message: aiChatErrorText(l10n, state.failure!),
      kind: AppSnackbarKind.error,
      dismissLabel: l10n.dismiss,
    );
  }

  void _send(String text) {
    final bloc = context.read<AiChatBloc>();
    final state = bloc.state;
    if (state is! AiChatReady || !state.canAsk || text.trim().isEmpty) return;
    _unsent?.close();
    _unsent = null;
    context.read<AiVoiceBloc>().add(const AiVoiceQuestionSent());
    bloc.add(AiChatQuestionSent(text));
    // Something half typed stays in the box when a button asks something else.
    if (_input.text == text) _input.clear();
  }

  Future<void> _report(AiMessage message) async {
    final bloc = context.read<AiChatBloc>();
    final outcome = await showAiReportSheet(context, studentId: bloc.studentId, messageId: message.id);
    if (outcome == null || !mounted) return;
    bloc.add(AiChatAnswerReported(message.id));
    final l10n = AppLocalizations.of(context);
    AppSnackbar.show(
      context,
      message: outcome == AiReportOutcome.sent ? l10n.aiReportSent : l10n.aiReportAlready,
      kind: outcome == AiReportOutcome.sent ? AppSnackbarKind.success : AppSnackbarKind.info,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ready = widget.ready;
    final failure = ready.failure;
    final question = ready.failedQuestion;
    // A network failure is said in a snackbar instead (see [_onUnsent]).
    final shownFailure = failure != null && !failure.isNetwork ? failure : null;
    final retry = shownFailure != null && question != null && aiChatCanRetry(shownFailure);
    final voice = context.watch<AiVoiceBloc>().state;
    final problem = voice.problem;
    final canAllowMic = problem == VoiceInputProblem.permissionDenied && PhoneSettings.available;
    // Under the lesson that was just given: the ways to go on with it. Each is a question like any other.
    final followUps = ready.canAsk && !voice.listening && canDrawLesson(ready.messages.lastOrNull?.parts ?? const [])
        ? [l10n.aiFollowSimpler, l10n.aiFollowExample, l10n.aiFollowQuiz]
        : const <String>[];
    final rows = <Widget>[
      _Bubble(
        key: const Key('aiChat.greeting'),
        mine: false,
        spoken: l10n.aiChatBuddySaid,
        text: l10n.aiChatGreeting(widget.child.firstName),
      ),
      for (final message in ready.messages)
        _Bubble(
          key: ValueKey('aiChat.message.${message.id}'),
          mine: message.sender == AiSender.user,
          spoken: message.sender == AiSender.user ? l10n.aiChatYouSaid : l10n.aiChatBuddySaid,
          text: message.content,
          parts: message.parts,
          announce: message.sender == AiSender.assistant && !_earlier.contains(message.id),
          // Every answer has the Report button (PRD 7.15).
          action: message.sender == AiSender.assistant
              ? _ReportButton(
                  key: ValueKey('aiChat.report.${message.id}'),
                  reported: ready.reported.contains(message.id),
                  onPressed: () => _report(message),
                )
              : null,
        ),
      if (followUps.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: ChoiceChipGroup<String>(
            key: const Key('aiChat.followUps'),
            options: followUps,
            labelOf: (followUp) => followUp,
            selected: null,
            onSelected: _send,
          ),
        ),
      if (ready.pending case final question?) _Bubble(mine: true, spoken: l10n.aiChatYouSaid, text: question),
      if (ready.answering)
        _Bubble(
          key: const Key('aiChat.streaming'),
          mine: false,
          spoken: l10n.aiChatBuddySaid,
          text: ready.streamed.isEmpty ? '${l10n.aiChatThinking}…' : ready.streamed,
          parts: ready.streamedParts,
        ),
    ];
    // At large text the box would be a narrow strip beside two buttons: the buttons go under it.
    final stacked = MediaQuery.textScalerOf(context).scale(14) > 20;
    final field = AppTextField(
      key: const Key('aiChat.input'),
      label: l10n.aiChatInputLabel,
      // The hint says what the box is for. At large text it would fill the box, so the short label is drawn instead.
      showLabel: stacked,
      hint: stacked ? null : l10n.aiChatInputHint,
      controller: _input,
      enabled: ready.canAsk && !voice.listening,
      minLines: 1,
      maxLines: 3,
      maxLength: 1000,
      counterFrom: 900,
      textInputAction: TextInputAction.send,
      onSubmitted: _send,
    );
    final buttons = [
      AppIconButton(
        key: const Key('aiChat.mic'),
        icon: voice.listening ? Icons.stop_circle_outlined : Icons.mic_none,
        tooltip: voice.listening ? l10n.aiVoiceMicStop : l10n.aiVoiceMicStart,
        tonal: voice.listening,
        onPressed: ready.canAsk || voice.listening
            ? () => context.read<AiVoiceBloc>().add(const AiVoiceMicToggled())
            : null,
      ),
      AppIconButton(
        key: const Key('aiChat.send'),
        icon: Icons.send,
        tooltip: l10n.aiChatSend,
        onPressed: ready.canAsk && !voice.listening ? () => _send(_input.text) : null,
      ),
    ];
    return MultiBlocListener(
      listeners: [
        BlocListener<AiVoiceBloc, AiVoiceState>(
          // What is heard goes into the message box, to be read and sent, or changed first.
          listenWhen: (before, now) => before.heard != now.heard && now.heard.isNotEmpty,
          listener: (context, state) => _input.value = TextEditingValue(
            text: state.heard,
            selection: TextSelection.collapsed(offset: state.heard.length),
          ),
        ),
        BlocListener<AiChatBloc, AiChatState>(
          listenWhen: (before, now) =>
              before is AiChatReady &&
              before.answering &&
              now is AiChatReady &&
              (now.failure?.isNetwork ?? false) &&
              now.failedQuestion != null,
          listener: (context, state) => _onUnsent(context, state as AiChatReady),
        ),
      ],
      child: Column(
        children: [
          Expanded(
            // Newest at the bottom, and the list stays there as the answer grows.
            child: ListView(
              key: const Key('aiChat.messages'),
              reverse: true,
              padding: const EdgeInsets.all(AppSpacing.screenMargin),
              children: rows.reversed.toList(),
            ),
          ),
          if (shownFailure != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screenMargin, 0, AppSpacing.screenMargin, AppSpacing.sm),
              child: InlineMessage.error(
                aiChatErrorText(l10n, shownFailure),
                key: const Key('aiChat.error'),
                actionLabel: retry ? l10n.retry : null,
                onAction: retry ? () => _send(question) : null,
              ),
            ),
          if (problem != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screenMargin, 0, AppSpacing.screenMargin, AppSpacing.sm),
              child: InlineMessage.error(
                aiVoiceErrorText(l10n, problem),
                key: const Key('aiChat.voiceProblem'),
                actionLabel: canAllowMic ? l10n.openSettings : null,
                onAction: canAllowMic ? () => unawaited(getIt<PhoneSettings>().open()) : null,
              ),
            ),
          if (voice.listening)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screenMargin, 0, AppSpacing.screenMargin, AppSpacing.sm),
              child: InlineMessage.info(l10n.aiVoiceListening, key: const Key('aiChat.listening')),
            ),
          if (ready.showsSuggestions && !voice.listening)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screenMargin, 0, AppSpacing.screenMargin, AppSpacing.sm),
              child: ChoiceChipGroup<String>(
                options: ready.suggestions,
                labelOf: (suggestion) => suggestion,
                selected: null,
                // At large text one long word fills a line: the chips then go in a row that scrolls, one line each.
                scrollable: MediaQuery.textScalerOf(context).scale(14) > 24,
                onSelected: _send,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screenMargin, 0, AppSpacing.screenMargin, AppSpacing.xs),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                l10n.aiChatQuestionsLeft(ready.remainingToday),
                key: const Key('aiChat.left'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screenMargin, 0, AppSpacing.screenMargin, AppSpacing.sm),
              child: stacked
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        field,
                        Row(mainAxisSize: MainAxisSize.min, children: buttons),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(child: field),
                        const SizedBox(width: AppSpacing.xs),
                        ...buttons,
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The Report button beside an answer: a flag, and a tick once the person has reported it.
class _ReportButton extends StatelessWidget {
  const new({required this.reported, required this.onPressed, super.key});

  final bool reported;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppIconButton(
      icon: reported ? Icons.check : Icons.flag_outlined,
      tooltip: reported ? l10n.aiReportedLabel : l10n.aiReport,
      onPressed: reported ? null : onPressed,
    );
  }
}

/// One message: the person's own to the right, the assistant's to the left. It is read out with who said it. A learning
/// answer is drawn from its parts.
class _Bubble extends StatelessWidget {
  const new({
    required this.mine,
    required this.spoken,
    required this.text,
    this.parts = const [],
    this.action,
    this.announce = false,
    super.key,
  });

  final bool mine;
  final String spoken;
  final String text;

  /// The parts of a learning answer, drawn in place of [text] when this version of the app reads them all.
  final List<AiPart> parts;

  /// A screen reader reads the message out when it appears: an answer that has just come, whole.
  final bool announce;

  /// Beside the bubble, level with its foot, outside what is read out as the message.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lesson = canDrawLesson(parts);
    final words = lesson ? aiLessonLabel(AppLocalizations.of(context), parts) : text;
    final bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.85),
      // The person's own words are filled with the accent, so the two sides of the talk are told apart at a glance.
      decoration: BoxDecoration(
        color: mine ? scheme.primary : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Semantics(
        label: '$spoken: $words',
        liveRegion: announce,
        excludeSemantics: true,
        child: lesson
            ? AiLessonView(parts)
            : Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(color: mine ? scheme.onPrimary : scheme.onSurface),
              ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Align(
        alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
        child: mine
            ? bubble
            : Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(child: bubble),
                  // The room of the flag is kept while there is none, so an answer does not wrap anew once it is whole.
                  SizedBox(width: AppSpacing.minTouchTarget, child: action),
                ],
              ),
      ),
    );
  }
}
