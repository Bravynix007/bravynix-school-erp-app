import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_icon_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/choice_chip_group.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat_repository.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/bloc/ai_chat_bloc.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/view/ai_chat_error_text.dart';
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
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.aiChatTitle, onBack: () => context.pop(), backTooltip: l10n.back),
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
    );
  }
}

class _Chat extends StatelessWidget {
  const new({required this.child});

  final LinkedChild child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AiChatBloc, AiChatState>(
      builder: (context, state) => switch (state) {
        AiChatLoading() => Padding(
          padding: const EdgeInsets.all(AppSpacing.screenMargin),
          child: SkeletonCards(semanticLabel: l10n.loading, heights: const [64, 96, 64]),
        ),
        AiChatFailed(:final failure) => StatePanel.error(
          key: const Key('aiChat.failed'),
          title: aiChatErrorText(l10n, failure),
          actionLabel: aiChatCanRetry(failure) ? l10n.retry : null,
          onAction: aiChatCanRetry(failure) ? () => context.read<AiChatBloc>().add(const AiChatStarted()) : null,
        ),
        AiChatReady() => _Conversation(child: child, ready: state),
      },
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

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send(String text) {
    final bloc = context.read<AiChatBloc>();
    final state = bloc.state;
    if (state is! AiChatReady || !state.canAsk || text.trim().isEmpty) return;
    bloc.add(AiChatQuestionSent(text));
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ready = widget.ready;
    final failure = ready.failure;
    final question = ready.failedQuestion;
    final retry = failure != null && question != null && aiChatCanRetry(failure);
    final rows = <Widget>[
      _Bubble(
        key: const Key('aiChat.greeting'),
        mine: false,
        spoken: l10n.aiChatBuddySaid,
        text: l10n.aiChatGreeting(widget.child.firstName),
      ),
      for (final message in ready.messages)
        _Bubble(
          mine: message.sender == AiSender.user,
          spoken: message.sender == AiSender.user ? l10n.aiChatYouSaid : l10n.aiChatBuddySaid,
          text: message.content,
        ),
      if (ready.pending case final question?) _Bubble(mine: true, spoken: l10n.aiChatYouSaid, text: question),
      if (ready.answering)
        _Bubble(
          key: const Key('aiChat.streaming'),
          mine: false,
          spoken: l10n.aiChatBuddySaid,
          text: ready.streamed.isEmpty ? '${l10n.aiChatThinking}…' : ready.streamed,
        ),
    ];
    return Column(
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
        if (failure != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screenMargin, 0, AppSpacing.screenMargin, AppSpacing.sm),
            child: InlineMessage.error(
              aiChatErrorText(l10n, failure),
              key: const Key('aiChat.error'),
              actionLabel: retry ? l10n.retry : null,
              onAction: retry ? () => _send(question) : null,
            ),
          ),
        if (ready.canAsk && ready.suggestions.isNotEmpty)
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
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: AppTextField(
                    key: const Key('aiChat.input'),
                    label: l10n.aiChatInputLabel,
                    hint: l10n.aiChatInputHint,
                    controller: _input,
                    enabled: ready.canAsk,
                    maxLines: 3,
                    maxLength: 1000,
                    textInputAction: TextInputAction.send,
                    onSubmitted: _send,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                AppIconButton(
                  key: const Key('aiChat.send'),
                  icon: Icons.send,
                  tooltip: l10n.aiChatSend,
                  onPressed: ready.canAsk ? () => _send(_input.text) : null,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One message: the person's own to the right, the assistant's to the left. It is read out with who said it.
class _Bubble extends StatelessWidget {
  const new({required this.mine, required this.spoken, required this.text, super.key});

  final bool mine;
  final String spoken;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Align(
      alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.85),
        decoration: BoxDecoration(
          color: mine ? scheme.primaryContainer : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Semantics(
          label: '$spoken: $text',
          excludeSemantics: true,
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(color: mine ? scheme.onPrimaryContainer : scheme.onSurface),
          ),
        ),
      ),
    );
  }
}
