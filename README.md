# Freelance Finder

Flutter app for discovering freelance projects. Android and Web targets.

## Completed milestone
- Modular Material 3 application and three-tab navigation.
- Catalog of three clearly labeled demo jobs with budgets and skill tags.
- Job details route with return navigation.
- Typed Job model with safe numeric JSON conversion.
- Navigation widget test at 320 x 568: passed.

## Verification
Run flutter pub get, flutter test, and flutter run.
Flutter test passes. flutter analyze currently crashes in the local Dart SDK
analysis server; static analysis is not yet verified.

## Next milestones
REST API and loading/error/retry; Provider favorites and cross-screen badge;
theme and offline persistence; debounce search; deep links; secure storage;
icon and splash; screenshots and defense guide.

Demo fixtures are temporary. API, persistence and bonuses are not complete.

## REST API milestone
The catalog now uses real HTTP requests to the included Dart server.
Start from the project root:
  dart run server/server.dart

Web default: http://127.0.0.1:8080/jobs
Override with:
  flutter run --dart-define=JOBS_API_URL=https://YOUR-HOST/jobs

Android emulator uses http://10.0.2.2:8080/jobs for local development.
Production deployment must use HTTPS. No cloud endpoint has been deployed yet;
the cloud REST API exam requirement remains pending.
The server accepts PORT, exposes GET /jobs and GET /health, and allows browser CORS.

Verified: both Flutter tests pass, including HTTP failure/retry and numeric parsing.
The catalog includes loading, success, empty, error and retry states, and pull-to-refresh.
