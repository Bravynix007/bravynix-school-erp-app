import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_repository.dart';
import 'package:bravynix_school_erp/features/auth/presentation/login/bloc/login_bloc.dart';
import 'package:bravynix_school_erp/features/auth/presentation/login/view/code_form.dart';
import 'package:bravynix_school_erp/features/auth/presentation/login/view/email_form.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:bravynix_school_erp/features/language/presentation/language_choice.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginBloc(getIt<AuthRepository>()),
      child: const LoginView(),
    );
  }
}

class LoginView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = context.watch<SessionBloc>().state;
    final endReason = session is SessionUnauthenticated ? session.endReason : null;

    return BlocListener<LoginBloc, LoginState>(
      listenWhen: (previous, current) => current.status == LoginStatus.success && current.session != null,
      listener: (context, state) => context.read<SessionBloc>().add(SessionSignedIn(state.session!)),
      child: BlocBuilder<LoginBloc, LoginState>(
        buildWhen: (previous, current) =>
            previous.step != current.step || previous.isSubmitting != current.isSubmitting,
        // The system back button of the code step goes back to the email, as the arrow does, and not out of the app.
        builder: (context, state) => PopScope(
          canPop: state.step == LoginStep.email,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) context.read<LoginBloc>().add(const LoginEmailReset());
          },
          child: AuthScaffold(
            action: const LanguageButton(),
            onBack: state.step == LoginStep.code ? () => context.read<LoginBloc>().add(const LoginEmailReset()) : null,
            backTooltip: l10n.useDifferentEmail,
            backEnabled: !state.isSubmitting,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (endReason != null) ...[
                  InlineMessage.info(_endReasonText(l10n, endReason)),
                  const SizedBox(height: AppSpacing.md),
                ],
                AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200),
                  child: state.step == LoginStep.email ? const EmailForm() : const CodeForm(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _endReasonText(AppLocalizations l10n, SessionEndReason reason) => switch (reason) {
    SessionEndReason.expired => l10n.sessionEndedExpired,
    SessionEndReason.blocked => l10n.sessionEndedBlocked,
    SessionEndReason.signedOutElsewhere => l10n.sessionEndedElsewhere,
    SessionEndReason.adminRevoked => l10n.sessionEndedAdminRevoked,
    SessionEndReason.emailChanged => l10n.sessionEndedEmailChanged,
    SessionEndReason.signOutIncomplete => l10n.signOutIncomplete,
    SessionEndReason.other => l10n.sessionEndedGeneric,
  };
}
