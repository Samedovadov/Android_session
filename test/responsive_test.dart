import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:freelance_finder/models/job.dart';
import 'package:freelance_finder/providers/app_state.dart';
import 'package:freelance_finder/screens/favorites/favorites_screen.dart';
import 'package:freelance_finder/screens/settings/settings_screen.dart';
import 'package:freelance_finder/screens/jobs/job_details_screen.dart';

void main() {
  for (final size in [const Size(320, 568), const Size(1280, 900)]) {
    testWidgets('Screens fit ${size.width} and theme changes propagate', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final state = AppState(await SharedPreferences.getInstance());
      addTearDown(state.dispose);
      const job = Job(
        id: 'x',
        title: 'Адаптивное мобильное приложение для бизнеса',
        client: 'Studio',
        budget: 100000,
        category: 'Разработка',
        description: 'Подробное описание проекта.',
        skills: ['Flutter', 'Dart', 'REST API'],
      );
      await state.toggleFavorite(job);
      for (final screen in [
        const FavoritesScreen(),
        const SettingsScreen(),
        const JobDetailsScreen(job: job),
      ]) {
        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: state,
            child: MaterialApp(home: Scaffold(body: screen)),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      await state.setDark(true);
      expect(state.dark, isTrue);
    });
  }
}
