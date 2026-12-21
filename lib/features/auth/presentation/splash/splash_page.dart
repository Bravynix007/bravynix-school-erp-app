import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/aurora_backdrop.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/features/auth/presentation/login/view/login_error_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Shown while the stored session is checked, and when that check could not
/// reach the server (the app is online only, system design 7).
class SplashPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final state = context.watch<SessionBloc>().state;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: AuroraBackdrop(
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, viewport) => SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Align(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 380,
                      minHeight: (viewport.maxHeight - AppSpacing.xl * 2).clamp(0, double.infinity),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const AuthLogoTile(large: true),
                        const SizedBox(height: AppSpacing.lg),
                        Semantics(
                          header: true,
                          child: Text(l10n.authSplashTitle, textAlign: TextAlign.center, style: text.displayMedium),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(l10n.authTagline, textAlign: TextAlign.center, style: text.bodyLarge),
                        const SizedBox(height: AppSpacing.xxl),
                        if (state case SessionRestoreFailed(:final failure))
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AuthHeading(title: l10n.authRestoreTitle),
                              const SizedBox(height: AppSpacing.md),
                              InlineMessage.error(loginErrorText(l10n, failure)),
                              const SizedBox(height: AppSpacing.md),
                              AppButton(
                                key: const Key('splash.retry'),
                                label: l10n.retry,
                                icon: Icons.refresh,
                                onPressed: () => context.read<SessionBloc>().add(const SessionStarted()),
                              ),
                            ],
                          )
                        else
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 232),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(l10n.authCheckingSession, textAlign: TextAlign.center, style: text.bodyMedium),
                                const SizedBox(height: AppSpacing.sm),
                                LinearProgressIndicator(
                                  semanticsLabel: l10n.loading,
                                  borderRadius: BorderRadius.circular(AppRadius.full),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
