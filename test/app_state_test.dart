import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:freelance_finder/providers/app_state.dart';
import 'package:freelance_finder/models/job.dart';
import 'package:freelance_finder/data/demo_jobs.dart';

void main() {
  test('Two quick favorites are both saved and restored', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final state = AppState(preferences);
    addTearDown(state.dispose);
    await Future.wait([
      state.toggleFavorite(demoJobs[0]),
      state.toggleFavorite(demoJobs[1]),
    ]);
    final restored = AppState(preferences);
    addTearDown(restored.dispose);
    expect(state.favorites.map((job) => job.id), ['1', '2']);
    expect(restored.favorites.map((job) => job.id), ['1', '2']);
  });
  test(
    'Restores theme and complete favorites from storage after recreation',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final state = AppState(prefs);
      const job = Job(
        id: '42',
        title: 'Offline project',
        client: 'Studio',
        budget: 150.5,
        category: 'Development',
        description: 'Saved description',
        skills: ['Dart'],
      );
      var updates = 0;
      state.addListener(() => updates++);
      await state.toggleFavorite(job);
      await state.setDark(true);
      expect(updates, 2);
      final restored = AppState(prefs);
      expect(restored.dark, isTrue);
      expect(restored.favorites.single.toJson(), job.toJson());
      await restored.toggleFavorite(job);
      expect(AppState(prefs).favorites, isEmpty);
      state.dispose();
      restored.dispose();
    },
  );

  test('Damaged favorite cache does not prevent startup', () async {
    SharedPreferences.setMockInitialValues({
      'favorites': 'broken',
      'applications': 'broken',
      'dark': true,
    });
    final state = AppState(await SharedPreferences.getInstance());
    expect(state.favorites, isEmpty);
    expect(state.applications, isEmpty);
    expect(state.dark, isTrue);
    state.dispose();
  });
}
