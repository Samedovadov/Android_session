import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/app_state.dart';
import 'screens/home_screen.dart';
import 'screens/jobs/linked_job_screen.dart';
import 'theme/app_theme.dart';

class FreelanceFinderApp extends StatelessWidget {
  const FreelanceFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return MaterialApp(
      title: 'Freelance Finder',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: state.dark ? ThemeMode.dark : ThemeMode.light,
      onGenerateInitialRoutes: (name) {
        final id = jobIdFromLink(name);
        return [
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: '/'),
            builder: (_) => const HomeScreen(),
          ),
          if (id != null)
            MaterialPageRoute<void>(
              settings: RouteSettings(name: name),
              builder: (_) => LinkedJobScreen(jobId: id),
            ),
        ];
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/') {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const HomeScreen(),
          );
        }
        final id = jobIdFromLink(settings.name ?? '');
        if (id == null) return null;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => LinkedJobScreen(jobId: id),
        );
      },
    );
  }
}
