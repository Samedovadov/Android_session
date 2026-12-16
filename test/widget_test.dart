import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelance_finder/app.dart';

void main() {
  testWidgets('Opens a job, returns and navigates tabs at narrow width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const FreelanceFinderApp());
    await tester.tap(find.text('Мобильное приложение для кофейни'));
    await tester.pumpAndSettle();
    expect(find.text('Описание проекта'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.bookmark_border));
    await tester.pumpAndSettle();
    expect(find.text('Пока нет сохранённых заказов'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Оформление'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
