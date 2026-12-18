import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:freelance_finder/app.dart';
import 'package:freelance_finder/providers/app_state.dart';

void main() {
  testWidgets(
    'Catalog opens details and saved job updates badge and favorites',
    (tester) async {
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
      final title = find.text('Мобильное приложение для кофейни');
      await tester.ensureVisible(title);
      await tester.tap(title);
      await tester.pumpAndSettle();
      expect(find.text('Описание проекта'), findsOneWidget);
      expect(find.byType(Hero), findsWidgets);
      await tester.tap(find.byTooltip('В избранное'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(state.favorites, hasLength(1));
      await tester.tap(find.text('Избранное'));
      await tester.pumpAndSettle();
      expect(find.text('Мобильное приложение для кофейни'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Search filters local catalog and clearing restores it', (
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
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Нет такого заказа');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Заказы не найдены'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Найдено: 3'), findsOneWidget);
  });
}
