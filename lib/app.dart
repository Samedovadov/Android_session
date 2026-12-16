import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

class FreelanceFinderApp extends StatelessWidget {
  const FreelanceFinderApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Freelance Finder',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: const HomeScreen(),
  );
}
