import 'package:flutter/material.dart';

import 'theme/app_theme.dart';

class WordLoomApp extends StatelessWidget {
  const WordLoomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WordLoom',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const Scaffold(
        body: Center(
          child: Text(
            'WordLoom',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}
