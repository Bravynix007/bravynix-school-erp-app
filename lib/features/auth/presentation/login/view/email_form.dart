import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/features/auth/presentation/login/bloc/login_bloc.dart';
import 'package:bravynix_school_erp/features/auth/presentation/login/view/login_error_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EmailForm extends StatefulWidget {
  const new({super.key});

  /// Good enough to catch typos; the server is the judge (API design 10.1).
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  State<EmailForm> createState() => _EmailFormState();
}

class _EmailFormState extends State<EmailForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email = TextEditingController(text: context.read<LoginBloc>().state.email);

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      context.read<LoginBloc>().add(LoginEmailSubmitted(_email.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = context.watch<LoginBloc>().state;
    final fieldError = state.failure?.fieldError('email')?.message;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthHeading(title: l10n.loginTitle, subtitle: l10n.loginSubtitle),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.failure != null && fieldError == null) ...[
                  InlineMessage.error(loginErrorText(l10n, state.failure!)),
                  const SizedBox(height: AppSpacing.md),
                ],
                ExcludeSemantics(child: Text(l10n.emailLabel, style: theme.textTheme.labelLarge)),
                const SizedBox(height: AppSpacing.xs),
                MergeSemantics(
                  child: Semantics(
                    label: l10n.emailLabel,
                    child: TextFormField(
                      key: const Key('login.email'),
                      controller: _email,
                      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.send,
                      autofillHints: const [AutofillHints.email, AutofillHints.username],
                      autocorrect: false,
                      enableSuggestions: false,
                      maxLength: 254,
                      // Keeps Send code, which is under the field, above the keyboard.
                      scrollPadding: const EdgeInsets.only(bottom: AppSpacing.xxl * 4),
                      buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                      decoration: InputDecoration(
                        hintText: l10n.authEmailExample,
                        prefixIcon: const Icon(Icons.mail_outline, size: 20),
                        errorText: fieldError,
                        errorMaxLines: 3,
                      ),
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (email.isEmpty) return l10n.emailRequired;
                        if (!EmailForm._emailPattern.hasMatch(email)) return l10n.emailInvalid;
                        return null;
                      },
                      onFieldSubmitted: (_) => _submit(),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  key: const Key('login.sendCode'),
                  label: l10n.sendCode,
                  icon: Icons.arrow_forward,
                  iconAlignment: IconAlignment.end,
                  loading: state.isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.authSignInHelp, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
