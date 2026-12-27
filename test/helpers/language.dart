import 'package:bravynix_school_erp/core/l10n/app_language.dart';
import 'package:bravynix_school_erp/core/storage/language_choice_store.dart';
import 'package:bravynix_school_erp/features/language/domain/language_repository.dart';
import 'package:bravynix_school_erp/features/language/presentation/bloc/language_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockLanguageRepository extends Mock implements LanguageRepository;

/// The language bloc the sign-in and Profile screens read: in English, with [offered] to choose from.
LanguageBloc languageBloc({
  Map<String, String> offered = const {'en': 'English'},
  LanguageRepository? repository,
}) => LanguageBloc(
  AppLanguage(initial: 'en', offered: offered),
  InMemoryLanguageChoiceStore(),
  repository ?? MockLanguageRepository(),
);
