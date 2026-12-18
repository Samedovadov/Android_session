import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:freelance_finder/models/job.dart';
import 'package:freelance_finder/providers/app_state.dart';
import 'package:freelance_finder/screens/favorites/favorites_screen.dart';
import 'package:freelance_finder/screens/jobs/job_details_screen.dart';

void main() {
  testWidgets(
    'Saving in details updates favorites; removing updates both views',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final state = AppState(await SharedPreferences.getInstance());
      addTearDown(state.dispose);
      const job = Job(
        id: 'a',
        title: 'Cross-screen project',
        client: 'Client',
        budget: 100,
        category: 'Code',
        description: 'Description',
        skills: ['Dart'],
      );
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: state,
          child: const MaterialApp(home: JobDetailsScreen(job: job)),
        ),
      );
      await tester.tap(find.byTooltip('В избранное'));
      await tester.pumpAndSettle();
      expect(state.favorites.single.id, 'a');
      expect(find.byTooltip('Удалить из избранного'), findsOneWidget);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: state,
          child: const MaterialApp(home: Scaffold(body: FavoritesScreen())),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Cross-screen project'), findsOneWidget);
      await tester.tap(find.byTooltip('Удалить из избранного'));
      await tester.pumpAndSettle();
      expect(find.text('Пока нет сохранённых заказов'), findsOneWidget);
      expect(state.isFavorite('a'), isFalse);
    },
  );
}
