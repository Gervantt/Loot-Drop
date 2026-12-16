import 'package:flutter/material.dart';

import 'core/app_info.dart';
import 'screens/home_shell.dart';

/// Root widget. Later milestones wrap it in repository and bloc providers.
class LootDropApp extends StatelessWidget {
  const LootDropApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: AppInfo.name,
      debugShowCheckedModeBanner: false,
      home: HomeShell(),
    );
  }
}
