import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'presentation/pages/main_navigation_page.dart';

/// The application root. Feature pages are added without changing [main].
class StudentExpenseTrackerApp extends StatelessWidget {
  const StudentExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Expense Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainNavigationPage(),
    );
  }
}
