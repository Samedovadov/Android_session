import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:freelance_finder/providers/app_state.dart';
import 'package:freelance_finder/data/demo_jobs.dart';
import 'package:freelance_finder/screens/settings/settings_screen.dart';

void main() {
  testWidgets('Edits and restores name; clearing requires confirmation', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final state = AppState(prefs);
    addTearDown(state.dispose);
    await state.toggleFavorite(demoJobs.first);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: Scaffold(body: SettingsScreen())),
      ),
    );
    await tester.tap(find.text('Имя пользователя'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Введите имя'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Алан');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(AppState(prefs).name, 'Алан');
    await tester.tap(find.text('Очистить избранное'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(state.favorites, hasLength(1));
    await tester.tap(find.text('Очистить избранное'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Очистить'));
    await tester.pumpAndSettle();
    expect(AppState(prefs).favorites, isEmpty);
    expect(state.name, 'Алан');
    expect(tester.takeException(), isNull);
  });
}
