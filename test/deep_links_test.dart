import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:freelance_finder/app.dart';
import 'package:freelance_finder/data/demo_jobs.dart';
import 'package:freelance_finder/providers/app_state.dart';
import 'package:freelance_finder/screens/jobs/linked_job_screen.dart';

void main() {
  testWidgets('Cold deep link preserves a back route to the catalog', (
    tester,
  ) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        'narxoz://store/product/1';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    SharedPreferences.setMockInitialValues({});
    final state = AppState(await SharedPreferences.getInstance());
    addTearDown(state.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const FreelanceFinderApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Детали заказа'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Найдено: 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Deep links accept only product paths and the expected scheme', () {
    expect(jobIdFromLink('narxoz://store/product/1'), '1');
    expect(jobIdFromLink('/product/2'), '2');
    expect(jobIdFromLink('https://other.example/product/1'), isNull);
    expect(jobIdFromLink('narxoz://other/product/1'), isNull);
    expect(jobIdFromLink('//other.example/product/1'), isNull);
    expect(jobIdFromLink('narxoz://store/other/1'), isNull);
    expect(jobIdFromLink('/product/'), isNull);
  });

  testWidgets('Local deep link shows details or a missing order', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState(await SharedPreferences.getInstance());
    addTearDown(state.dispose);
    for (final id in ['1', 'missing']) {
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: state,
          child: MaterialApp(
            home: LinkedJobScreen(key: ValueKey(id), jobId: id),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(id == '1' ? demoJobs.first.title : 'Заказ не найден'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Search waits for a pause and cancels the previous timer', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState(await SharedPreferences.getInstance());
    addTearDown(state.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const FreelanceFinderApp(),
      ),
    );
    await tester.enterText(find.byType(TextField), 'несуществующий');
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Найдено: 3'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'кофейни');
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Найдено: 3'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Найдено: 1'), findsOneWidget);
    await tester.tap(find.text('Настройки'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
