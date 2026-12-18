import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:freelance_finder/app.dart';
import 'package:freelance_finder/data/demo_jobs.dart';
import 'package:freelance_finder/providers/app_state.dart';

void main() {
  test('Applications restore, edit without duplicates and preserve withdrawn status', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final state = AppState(prefs);
    addTearDown(state.dispose);
    final job = demoJobs.first;
    await state.prepareApplication(job, 'Готов выполнить этот проект.');
    await state.prepareApplication(
      job,
      'Есть опыт похожих проектов.',
      price: 175000,
      days: 14,
    );
    expect(state.applications, hasLength(1));
    await state.withdrawApplication(job.id);
    final restored = AppState(prefs);
    addTearDown(restored.dispose);
    expect(restored.applications.single.status, 'Отозван');
    expect(restored.applications.single.price, 175000);
    expect(restored.applications.single.days, 14);
    expect(restored.applications.single.message, 'Есть опыт похожих проектов.');
    await restored.prepareApplication(job, 'Новое предложение для проекта.');
    expect(restored.applicationFor(job.id)!.status, 'Подготовлен');
    await expectLater(
      restored.prepareApplication(job, 'мало'),
      throwsA(isA<ArgumentError>()),
    );
  });

  testWidgets('Prepare, edit and withdraw from the application tab at 320px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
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
    final title = find.text(demoJobs.first.title);
    await tester.ensureVisible(title);
    await tester.pumpAndSettle();
    await tester.tap(title);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Откликнуться'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Откликнуться'));
    await tester.pumpAndSettle();
    final save = find.text('Сохранить отклик');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Напишите хотя бы 10 символов'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ваша цена, ₸'),
      '170000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Срок, дней'),
      '10',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ваше предложение'),
      'Готов сделать приложение на Flutter.',
    );
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отклики'));
    await tester.pumpAndSettle();
    expect(find.text('Статус отклика: Подготовлен'), findsOneWidget);
    await tester.ensureVisible(find.text('Отозвать'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отозвать'));
    await tester.pumpAndSettle();
    expect(find.text('Отозвать предложение?'), findsOneWidget);
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(state.applicationFor(demoJobs.first.id)!.withdrawn, isFalse);
    await tester.tap(find.text('Отозвать'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Отозвать'));
    await tester.pumpAndSettle();
    expect(find.text('Статус отклика: Отозван'), findsOneWidget);
    expect(state.applicationFor(demoJobs.first.id)!.price, 170000);
    expect(state.applicationFor(demoJobs.first.id)!.days, 10);
    await tester.tap(find.text('Настройки'));
    await tester.pumpAndSettle();
    expect(find.text('Профиль'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
