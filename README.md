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
