import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/android_screen_protection.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/device/device_phone_settings.dart';
import 'package:bravynix_school_erp/core/device/phone_settings.dart';
import 'package:bravynix_school_erp/core/device/screen_protection.dart';
import 'package:bravynix_school_erp/core/l10n/app_language.dart';
import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/network/network_status.dart';
import 'package:bravynix_school_erp/core/photos/photo_links.dart';
import 'package:bravynix_school_erp/core/storage/accent_choice_store.dart';
import 'package:bravynix_school_erp/core/storage/child_choice_store.dart';
import 'package:bravynix_school_erp/core/storage/install_marker.dart';
import 'package:bravynix_school_erp/core/storage/institution_choice_store.dart';
import 'package:bravynix_school_erp/core/storage/language_choice_store.dart';
import 'package:bravynix_school_erp/core/storage/speaker_choice_store.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/core/voice/speech_recognizer.dart';
import 'package:bravynix_school_erp/core/voice/speech_synthesizer.dart';
import 'package:bravynix_school_erp/features/academic_years/data/academic_years_repository_impl.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/achievements/data/achievements_repository_impl.dart';
import 'package:bravynix_school_erp/features/achievements/domain/achievements_repository.dart';
import 'package:bravynix_school_erp/features/admissions/data/admissions_repository_impl.dart';
import 'package:bravynix_school_erp/features/admissions/domain/admissions_repository.dart';
import 'package:bravynix_school_erp/features/ads/data/ads_repository_impl.dart';
import 'package:bravynix_school_erp/features/ads/domain/ads_repository.dart';
import 'package:bravynix_school_erp/features/ai_chat/data/ai_chat_repository_impl.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat_repository.dart';
import 'package:bravynix_school_erp/features/ai_reports/data/ai_reports_repository_impl.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_reports_repository.dart';
import 'package:bravynix_school_erp/features/announcements/data/announcements_repository_impl.dart';
import 'package:bravynix_school_erp/features/announcements/domain/announcements_repository.dart';
import 'package:bravynix_school_erp/features/attendance/data/attendance_repository_impl.dart';
import 'package:bravynix_school_erp/features/attendance/domain/attendance_repository.dart';
import 'package:bravynix_school_erp/features/audit/data/audit_repository_impl.dart';
import 'package:bravynix_school_erp/features/audit/domain/audit_repository.dart';
import 'package:bravynix_school_erp/features/auth/data/auth_repository_impl.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_repository.dart';
import 'package:bravynix_school_erp/features/blocks/data/blocks_repository_impl.dart';
import 'package:bravynix_school_erp/features/blocks/domain/blocks_repository.dart';
import 'package:bravynix_school_erp/features/checklists/data/checklists_repository_impl.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklists_repository.dart';
import 'package:bravynix_school_erp/features/classes/data/classes_repository_impl.dart';
import 'package:bravynix_school_erp/features/classes/domain/class_catalogue.dart';
import 'package:bravynix_school_erp/features/classes/domain/classes_repository.dart';
import 'package:bravynix_school_erp/features/classroom/data/classroom_repository_impl.dart';
import 'package:bravynix_school_erp/features/classroom/domain/classroom.dart';
import 'package:bravynix_school_erp/features/diary/data/diary_repository_impl.dart';
import 'package:bravynix_school_erp/features/diary/domain/diary_repository.dart';
import 'package:bravynix_school_erp/features/documents/data/documents_repository_impl.dart';
import 'package:bravynix_school_erp/features/documents/domain/documents_repository.dart';
import 'package:bravynix_school_erp/features/events/data/events_repository_impl.dart';
import 'package:bravynix_school_erp/features/events/domain/events_repository.dart';
import 'package:bravynix_school_erp/features/exams/data/exam_papers_repository_impl.dart';
import 'package:bravynix_school_erp/features/exams/data/exams_repository_impl.dart';
import 'package:bravynix_school_erp/features/exams/data/marks_sheets_repository_impl.dart';
import 'package:bravynix_school_erp/features/exams/data/results_repository_impl.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_papers_repository.dart';
import 'package:bravynix_school_erp/features/exams/domain/exams_repository.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheets_repository.dart';
import 'package:bravynix_school_erp/features/exams/domain/results_repository.dart';
import 'package:bravynix_school_erp/features/fees/data/fees_repository_impl.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/files/data/cached_photo_links.dart';
import 'package:bravynix_school_erp/features/files/data/device_file_picking.dart';
import 'package:bravynix_school_erp/features/files/data/files_repository_impl.dart';
import 'package:bravynix_school_erp/features/files/data/object_store.dart';
import 'package:bravynix_school_erp/features/files/data/url_file_opening.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/grade_bands/data/grade_bands_repository_impl.dart';
import 'package:bravynix_school_erp/features/grade_bands/domain/grade_bands_repository.dart';
import 'package:bravynix_school_erp/features/home/data/home_repository_impl.dart';
import 'package:bravynix_school_erp/features/home/domain/home_repository.dart';
import 'package:bravynix_school_erp/features/imports/data/imports_repository_impl.dart';
import 'package:bravynix_school_erp/features/imports/domain/bulk_import.dart';
import 'package:bravynix_school_erp/features/institutions/data/institutions_repository_impl.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:bravynix_school_erp/features/language/data/language_repository_impl.dart';
import 'package:bravynix_school_erp/features/language/domain/language_repository.dart';
import 'package:bravynix_school_erp/features/masters/data/masters_repository_impl.dart';
import 'package:bravynix_school_erp/features/masters/domain/masters_repository.dart';
import 'package:bravynix_school_erp/features/notes/data/notes_repository_impl.dart';
import 'package:bravynix_school_erp/features/notes/domain/notes_repository.dart';
import 'package:bravynix_school_erp/features/notifications/data/notifications_repository_impl.dart';
import 'package:bravynix_school_erp/features/notifications/domain/notifications_repository.dart';
import 'package:bravynix_school_erp/features/platform_dues/data/platform_dues_repository_impl.dart';
import 'package:bravynix_school_erp/features/platform_dues/domain/platform_dues_repository.dart';
import 'package:bravynix_school_erp/features/push/data/push_device_repository_impl.dart';
import 'package:bravynix_school_erp/features/push/domain/push_device_repository.dart';
import 'package:bravynix_school_erp/features/push/domain/push_messaging.dart';
import 'package:bravynix_school_erp/features/push/domain/push_registrar.dart';
import 'package:bravynix_school_erp/features/sections/data/sections_repository_impl.dart';
import 'package:bravynix_school_erp/features/sections/domain/sections_repository.dart';
import 'package:bravynix_school_erp/features/staff/data/staff_repository_impl.dart';
import 'package:bravynix_school_erp/features/staff/domain/staff_repository.dart';
import 'package:bravynix_school_erp/features/students/data/students_repository_impl.dart';
import 'package:bravynix_school_erp/features/students/domain/students_repository.dart';
import 'package:bravynix_school_erp/features/subjects/data/subjects_repository_impl.dart';
import 'package:bravynix_school_erp/features/subjects/domain/subjects_repository.dart';
import 'package:bravynix_school_erp/features/teaching_assignments/data/teaching_assignments_repository_impl.dart';
import 'package:bravynix_school_erp/features/teaching_assignments/domain/teaching_assignments_repository.dart';
import 'package:bravynix_school_erp/features/time_slots/data/time_slots_repository_impl.dart';
import 'package:bravynix_school_erp/features/time_slots/domain/time_slots_repository.dart';
import 'package:bravynix_school_erp/features/timetable/data/timetable_repository_impl.dart';
import 'package:bravynix_school_erp/features/timetable/domain/timetable_repository.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

/// The service locator. Only the composition root (this file, the router and
/// page `BlocProvider`s) reads it; blocs and repositories get their
/// dependencies through constructors, so tests pass fakes directly.
final GetIt getIt = GetIt.instance;

/// Registers app-wide services. Tests override [device], [tokens],
/// [installMarker], [network], [httpAdapter] or [push] to run without a phone or a network, and [appLanguage] to offer
/// languages of their own.
Future<void> configureDependencies(
  AppConfig config, {
  AppDevice? device,
  TokenStorage? tokens,
  InstallMarker? installMarker,
  NetworkStatus? network,
  HttpClientAdapter? httpAdapter,
  PushMessaging? push,
  AppLanguage? appLanguage,
}) async {
  await getIt.reset();
  final language = appLanguage ?? AppLanguage();
  // The language shown last, read before the first frame, so the splash and the first call are already in it.
  final languageChoice = PreferencesLanguageChoiceStore();
  final remembered = await languageChoice.read();
  if (remembered != null) language.use(remembered);
  final events = ApiEvents();
  final appDevice = device ?? await AppDevice.load();
  final tokenStorage = tokens ?? SecureTokenStorage();
  // Used when the splash restores the session, after runApp (re-review R-A2).
  final marker = installMarker ?? PreferencesInstallMarker();

  getIt
    ..registerSingleton<AppConfig>(config)
    ..registerSingleton<AppLanguage>(language)
    ..registerSingleton<ApiEvents>(events, dispose: (events) => events.dispose())
    ..registerSingleton<AppDevice>(appDevice)
    ..registerSingleton<TokenStorage>(tokenStorage)
    ..registerLazySingleton<ApiClient>(
      () => createApiClient(
        config: config,
        device: appDevice,
        tokens: tokenStorage,
        events: events,
        language: () => language.value,
        network: network ?? DeviceNetworkStatus(),
        adapter: httpAdapter,
      ),
    )
    ..registerLazySingleton<AcademicYearsRepository>(() => AcademicYearsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<TimeSlotsRepository>(() => TimeSlotsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<GradeBandsRepository>(() => GradeBandsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<FeesRepository>(() => FeesRepositoryImpl(api: getIt()))
    ..registerLazySingleton<ExamsRepository>(() => ExamsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<ExamPapersRepository>(() => ExamPapersRepositoryImpl(api: getIt()))
    ..registerLazySingleton<MarksSheetsRepository>(() => MarksSheetsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<ResultsRepository>(() => ResultsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<AttendanceRepository>(() => AttendanceRepositoryImpl(api: getIt()))
    ..registerLazySingleton<DiaryRepository>(() => DiaryRepositoryImpl(api: getIt()))
    ..registerLazySingleton<TimetableRepository>(() => TimetableRepositoryImpl(api: getIt()))
    ..registerLazySingleton<AiChatRepository>(() => AiChatRepositoryImpl(api: getIt()))
    ..registerLazySingleton<SpeechRecognizer>(() => DeviceSpeechRecognizer(() => language.value))
    ..registerLazySingleton<SpeechSynthesizer>(DeviceSpeechSynthesizer.new)
    ..registerLazySingleton<SpeakerChoiceStore>(PreferencesSpeakerChoiceStore.new)
    ..registerLazySingleton<ClassesRepository>(() => ClassesRepositoryImpl(api: getIt()))
    ..registerLazySingleton(() => ClassCatalogue(getIt(), getIt()))
    ..registerLazySingleton<SectionsRepository>(() => SectionsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<ClassroomRepository>(() => ClassroomRepositoryImpl(api: getIt()))
    ..registerLazySingleton<AchievementsRepository>(() => AchievementsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<StaffRepository>(() => StaffRepositoryImpl(api: getIt()))
    ..registerLazySingleton<AdmissionsRepository>(() => AdmissionsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<StudentsRepository>(() => StudentsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<ImportsRepository>(() => ImportsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<SubjectsRepository>(() => SubjectsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<TeachingAssignmentsRepository>(() => TeachingAssignmentsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<FilesRepository>(
      () => FilesRepositoryImpl(
        api: getIt(),
        store: ObjectStore(ObjectStore.createDio(adapter: httpAdapter)),
      ),
    )
    ..registerLazySingleton<PhotoLinks>(() => CachedPhotoLinks(getIt()))
    ..registerLazySingleton<FilePicking>(DeviceFilePicking.new)
    ..registerLazySingleton<FileOpening>(UrlFileOpening.new)
    ..registerLazySingleton<DocumentsRepository>(() => DocumentsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<ScreenProtection>(AndroidScreenProtection.new)
    ..registerLazySingleton<PhoneSettings>(DevicePhoneSettings.new)
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        api: getIt(),
        tokens: tokenStorage,
        installMarker: marker,
        device: appDevice,
        events: events,
      ),
    )
    ..registerLazySingleton<EventsRepository>(() => EventsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<AdsRepository>(() => AdsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<HomeRepository>(() => HomeRepositoryImpl(api: getIt()))
    ..registerLazySingleton<AuditRepository>(() => AuditRepositoryImpl(api: getIt()))
    ..registerLazySingleton<ChecklistsRepository>(() => ChecklistsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<NotesRepository>(() => NotesRepositoryImpl(api: getIt()))
    ..registerLazySingleton<AnnouncementsRepository>(() => AnnouncementsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<NotificationsRepository>(() => NotificationsRepositoryImpl(api: getIt()))
    ..registerSingleton<PushMessaging>(push ?? const UnavailablePushMessaging())
    ..registerLazySingleton<PushDeviceRepository>(
      () => PushDeviceRepositoryImpl(api: getIt(), device: appDevice, language: () => language.value),
    )
    ..registerLazySingleton(() => PushRegistrar(getIt(), getIt()))
    ..registerLazySingleton<BlocksRepository>(() => BlocksRepositoryImpl(api: getIt()))
    ..registerLazySingleton<InstitutionsRepository>(() => InstitutionsRepositoryImpl(api: getIt()))
    ..registerLazySingleton<InstitutionChoiceStore>(PreferencesInstitutionChoiceStore.new)
    ..registerLazySingleton<ChildChoiceStore>(PreferencesChildChoiceStore.new)
    ..registerLazySingleton<AccentChoiceStore>(PreferencesAccentChoiceStore.new)
    ..registerSingleton<LanguageChoiceStore>(languageChoice)
    ..registerLazySingleton<LanguageRepository>(() => LanguageRepositoryImpl(api: getIt()))
    ..registerLazySingleton<MastersRepository>(() => MastersRepositoryImpl(api: getIt()))
    ..registerLazySingleton<PlatformDuesRepository>(() => PlatformDuesRepositoryImpl(api: getIt()))
    ..registerLazySingleton<AiReportsRepository>(() => AiReportsRepositoryImpl(api: getIt()));
}
