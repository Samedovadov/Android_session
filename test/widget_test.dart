import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:freelance_finder/screens/jobs_screen.dart';
import 'package:freelance_finder/services/job_api.dart';

void main() {
  const job = {
    'id': '1',
    'title': 'Flutter project',
    'client': 'Studio',
    'budget': 150,
    'category': 'Development',
    'description': 'Build an app',
    'skills': ['Flutter'],
  };

  test(
    'Converts integer and fractional budgets and rejects malformed JSON',
    () async {
      final api = JobApi(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode([
              job,
              {...job, 'budget': 150.5},
            ]),
            200,
          ),
        ),
      );
      addTearDown(api.close);
      final jobs = await api.fetchJobs();
      expect(jobs.map((j) => j.budget), [150.0, 150.5]);
      final broken = JobApi(
        client: MockClient((_) async => http.Response('{}', 200)),
      );
      addTearDown(broken.close);
      await expectLater(broken.fetchJobs(), throwsA(isA<JobApiException>()));
    },
  );

  testWidgets('Shows error, retries successfully and opens details at 320px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var calls = 0;
    final api = JobApi(
      client: MockClient((_) async {
        calls++;
        return calls == 1
            ? http.Response('unavailable', 503)
            : http.Response(jsonEncode([job]), 200);
      }),
    );
    addTearDown(api.close);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: JobsScreen(api: api)),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(calls, 2);
    await tester.tap(find.text('Flutter project'));
    await tester.pumpAndSettle();
    expect(find.text('Описание проекта'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
