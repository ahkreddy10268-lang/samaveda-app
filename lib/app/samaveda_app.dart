import 'package:flutter/material.dart';
import '../features/guest/guest_shell.dart';
import '../theme/app_theme.dart';

class SaMaVeDaApp extends StatelessWidget {
  const SaMaVeDaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SaMaVeDa Music Academy',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: const GuestShell(),
  );
}
