# bravynix-school-erp-app

The Bravynix ERP **mobile app** (Android and iOS) for Society Owners, Institution Admins,
Teachers / Staff and Students / Parents. Super Admins use the web console instead.

Flutter 3.47 (Dart 3.13), **Bloc** for state, **GoRouter** for navigation, feature-first clean
architecture (system design 6, ADR stack row "Mobile app").

## Quick start

```bash
flutter pub get
flutter run --dart-define-from-file=config/prod.json
```

There is one build: it talks to the live API at
`https://api-699410771389.asia-south1.run.app/v1` (`config/prod.json`), so every run, from VS Code too, uses
the live server and its real data. That address is the API's Cloud Run address until the API has its own domain
(API design 5.1); switch `config/prod.json` to that domain before the first store release, because the address is
compiled into every installed app. Config values are compiled into the app: nothing secret goes in `config/`. A
build without the config file refuses to start, and so does one whose URL is not HTTPS.

A debug build prints every API call to the device log with its real data, sign-in tokens and codes
included (Aadhaar numbers stay hidden). Give testers a profile or release build, which print none.

**Release signing.** Store builds are signed with the release key from `android/key.properties`
(copy `android/key.properties.example`) or, in CI, the `ANDROID_KEYSTORE_PATH`,
`ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD` secrets; all four
must be set and non-blank. Without a key, a release APK falls back to the debug key for testing on a
phone and the build prints a warning; a release bundle (`flutter build appbundle`) fails before any task runs, so no
debug-signed store bundle is ever written. Neither the key nor its properties are ever committed.

**Release builds**: `flutter build <apk|appbundle|ipa> --release --dart-define-from-file=config/prod.json`.
Raise `version` in `pubspec.yaml` for every build you hand out: the console forces an update by that
version name, and it cannot tell two builds with the same name apart.

| Command                                         | What it does                                  |
| ----------------------------------------------- | --------------------------------------------- |
| `flutter analyze --fatal-infos`                 | very_good_analysis lints, strict types        |
| `dart format .`                                 | Formats at a 120-column page width            |
| `flutter test --coverage`                       | Unit, bloc and widget tests                   |
| `flutter gen-l10n`                              | Regenerates `lib/l10n/gen` from the ARB files |
| `flutter build apk --dart-define-from-file=config/prod.json` | Android build |

## Live checks

`flutter test` never touches a network. `live_test/` signs in against a real backend through the app's own
client, repository and models (AUTH-01 to AUTH-04, AUTH-06, ME-01 and the lock after five wrong codes). It is run by hand:

```bash
# In bravynix-school-erp-backend: a freshly migrated and seeded database, and
#   OTP_DEV_ECHO=true EMAIL_DRIVER=memory node dist/main.js
flutter test live_test --concurrency=1 --dart-define=LIVE_API=http://localhost:3000/v1
```

The files share one database, so they run one at a time (`--concurrency=1`).

It uses the seeded `so-a1`, `so-a2` and `so-a3` accounts (`LIVE_EMAIL`, `LIVE_OTHER_EMAIL` and
`LIVE_LOCK_EMAIL` change them). The last test leaves `LIVE_LOCK_EMAIL` locked for 30 minutes, so reseed before
a second run. Without `LIVE_API` the files are skipped.

`live_test/qa_live_roles_test.dart` also gives `so-a2` a second Owner seat and takes it away again by SQL, so
it needs `psql` as the `postgres` user and the name of the backend's database
(`--dart-define=LIVE_DB=school_erp_live`); without `LIVE_DB` it is skipped. Reseed before running it twice.

## Push alerts (Firebase)

Alerts arrive through Firebase Cloud Messaging (SDD 18). The Firebase client files are **not committed**: they hold the
project's API key, so each machine and release job takes them from the Firebase console (project
`bravynix-school-erp`, Project settings, Your apps). Without them the app still builds and runs, with no push:
alerts reach the inbox only, and a release bundle refuses to build without the Android file.

| File                       | Goes to                                                                      |
| -------------------------- | ---------------------------------------------------------------------------- |
| `google-services.json`     | `android/app/`                                                               |
| `GoogleService-Info.plist` | `ios/Runner/` (a build step copies it into the app)                          |

On iOS, alerts also need the APNs authentication key uploaded in Firebase (Project settings, Cloud Messaging) and the
Push Notifications capability on the App ID; the entitlement and the background mode are in the project. A tap on an
alert opens the inbox, and the notice there opens what it is about. The server side is in
`bravynix-school-erp-backend` (`PUSH_DRIVER=firebase`).

## Layout

```
lib/
  main.dart, bootstrap.dart   Entry point; error handlers, Bloc observer, DI, runApp
  app/
    config/                   AppConfig from --dart-define-from-file
    di/injection.dart         get_it registrations (the composition root)
    router/                   GoRouter, the session redirect, route paths
    app.dart                  MaterialApp.router, theme, localisation, SessionBloc
  core/                       Shared by every feature; knows no feature
    network/                  ApiClient (Dio), envelope, ApiFailure, interceptors
    storage/                  Token storage (Keychain / Keystore)
    device/                   App version and platform for the version gate
    theme/, format/, l10n/, widgets/, bloc/
  features/<feature>/
    domain/                   Entities and repository interfaces (plain Dart)
    data/                     Repository implementations and JSON models
    presentation/             Blocs (bloc/) and widgets (view/)
  l10n/arb/                   Strings; app_en.arb is the template
test/                         Mirrors lib/; helpers/ has the fake HTTP adapter and mocks
```

A feature imports `core/`, its own folders and the app-wide session
(`features/auth/presentation/session`), never another feature's `data/` or screens. Shared pieces
move to `core/`.

## Rules every change follows

- **The API is the security boundary.** Screens are hidden by role for convenience only; every
  call is authorised by the API (system design 13).
- **All API calls go through `ApiClient`** in a repository. Blocs and widgets never see Dio.
  Failures are `ApiFailure`; branch on `failure.code`, never on `message` (API design 8).
- **Tokens live in secure storage only** (Keychain / Keystore, never backed up), both in one
  value so a write is all or nothing. The first start of each install clears them, because the
  iOS Keychain outlives an uninstall. The auth interceptor adds the access token, refreshes once
  on `TOKEN_EXPIRED` with refreshes serialised (a refresh token is single use), and signs out on
  any other 401. A refresh that fails without a 401 (offline, 5xx, 426) keeps the tokens.
- **Every request carries `X-App-Version`, `X-App-Platform`, `X-Request-Id` and
  `Accept-Language`.** A 426 opens the "Update required" screen.
- **State lives in blocs, never cubits** (owner decision, 1 Nov 2026): sealed `Equatable` events and states and a `Bloc` per screen, in `presentation/bloc/<name>_bloc.dart`, as `SessionBloc` does; dependencies come through
  constructors (get_it is read only in `app/di`, the router and page `BlocProvider`s). Time comes
  from an injectable clock where it matters.
- **Every string is in `lib/l10n/arb/app_en.arb`.** Seven languages are supported (en, hi, kn,
  ml, mr, ta, te). A translation is `app_<code>.arb` beside it and is added whole: the app offers
  every language it has a file for, and `test/core/l10n/app_texts_test.dart` fails on a text that
  is missing or left in English. A new English text needs its translations in the same change.
  Layouts must survive 40% longer labels and large text sizes.
- **Money is a decimal string** from the API, formatted without `double`. Dates are DD-MM-YYYY,
  times 24 h in IST.
- **No passwords anywhere.** Login is email plus a 6-digit code.
- Comments cite the doc section they implement, e.g. "API design 6.2".
- **Colours, text styles, spacing and radii come from `lib/core/theme/`** (see
  `DESIGN_TOKENS.md`). A screen never writes a `Color(0x...)`, a `fontSize` or a `TextStyle(`;
  a test fails the build if one appears outside the theme folder. The theme switch changes the
  accent only: status and attendance colours never follow it.
