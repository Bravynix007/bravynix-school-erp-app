import 'dart:async';

import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/choice_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/menu_list_tile.dart';
import 'package:bravynix_school_erp/features/auth/presentation/login/view/login_error_text.dart';
import 'package:bravynix_school_erp/features/language/presentation/bloc/language_bloc.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Asks for one of the offered languages, each under its own name; null when the sheet is dismissed.
Future<String?> _ask(BuildContext context, LanguageState state) async {
  final choice = await showChoiceSheet(
    context,
    title: AppLocalizations.of(context).languageTitle,
    options: [for (final MapEntry(:key, :value) in state.offered.entries) (id: key, name: value)],
    selected: state.language,
    keyPrefix: 'language',
  );
  return choice?.id;
}

/// The language row of Profile (PRD 6.3, 11.3). It is not there while the app has one language.
class LanguageMenuTile extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<LanguageBloc, LanguageState>(
      listenWhen: (previous, current) => current.failure != null && previous.failure != current.failure,
      listener: (context, state) => AppSnackbar.show(
        context,
        message: loginErrorText(AppLocalizations.of(context), state.failure!),
        kind: AppSnackbarKind.error,
        dismissLabel: AppLocalizations.of(context).dismiss,
      ),
      builder: (context, state) => state.offersChoice
          ? MenuListTile(
              key: const Key('profile.language'),
              icon: Icons.translate,
              title: l10n.languageTitle,
              subtitle: state.offered[state.language],
              trailing: state.saving
                  ? SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, semanticsLabel: l10n.languageTitle),
                    )
                  : null,
              onTap: state.saving
                  ? null
                  : () async {
                      final bloc = context.read<LanguageBloc>();
                      final language = await _ask(context, state);
                      if (language != null) bloc.add(LanguageChosen(language));
                    },
            )
          : const SizedBox.shrink(),
    );
  }
}

/// The language button of the sign-in screen: it shows the language in use and changes it before there is an account.
class LanguageButton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<LanguageBloc>().state;
    if (!state.offersChoice) return const SizedBox.shrink();
    // Read out as one control: "Language, English".
    return MergeSemantics(
      child: Semantics(
        label: AppLocalizations.of(context).languageTitle,
        child: AppButton(
          key: const Key('login.language'),
          label: state.offered[state.language]!,
          icon: Icons.translate,
          variant: AppButtonVariant.text,
          size: AppButtonSize.medium,
          onPressed: () async {
            final bloc = context.read<LanguageBloc>();
            final language = await _ask(context, state);
            if (language != null) bloc.add(LanguagePicked(language));
          },
        ),
      ),
    );
  }
}
