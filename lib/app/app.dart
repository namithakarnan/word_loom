import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'main_navigation_screen.dart';

class WordLoomApp extends StatelessWidget {
  const WordLoomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WordLoom',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MainNavigationScreen(),
    );
  }
}
