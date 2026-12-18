import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:freelance_finder/data/demo_jobs.dart';
import 'package:freelance_finder/providers/app_state.dart';

void main() {
  test('Old saved offers load with defaults and invalid terms do not overwrite them', () async {
    final job = demoJobs.first;
    SharedPreferences.setMockInitialValues({
      'applications': jsonEncode([
        {
          'job': job.toJson(),
          'message': 'Старое сохранённое предложение',
          'withdrawn': false,
        },
      ]),
    });
    final prefs = await SharedPreferences.getInstance();
    final state = AppState(prefs);
    addTearDown(state.dispose);
    expect(state.applications.single.price, job.budget);
    expect(state.applications.single.days, 7);
    for (final price in [0.0, -1.0, double.nan, double.infinity]) {
      await expectLater(
        state.prepareApplication(job, 'Новый текст предложения', price: price),
        throwsA(isA<ArgumentError>()),
      );
    }
    await expectLater(
      state.prepareApplication(job, 'Новый текст предложения', days: 0),
      throwsA(isA<ArgumentError>()),
    );
    expect(
      AppState(prefs).applications.single.message,
      'Старое сохранённое предложение',
    );
  });
}
