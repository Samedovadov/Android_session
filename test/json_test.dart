import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelance_finder/data/demo_jobs.dart';
import 'package:freelance_finder/models/job.dart';

void main() {
  test('Catalog decodes JSON with integer and fractional budgets', () {
    expect(demoJobs, hasLength(3));
    expect(demoJobs.first.budget, 180000.0);
    expect(demoJobs[1].budget, 95000.5);
    expect(demoJobs[1].budgetLabel, '95000.50 ₸');
  });

  test('Job survives JSON serialization without losing fields', () {
    final original = demoJobs.first;
    final encoded = jsonEncode(original.toJson());
    final restored = Job.fromJson(jsonDecode(encoded) as Map<String, dynamic>);
    expect(restored.toJson(), original.toJson());
  });
}
