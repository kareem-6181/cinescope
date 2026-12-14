import 'package:flutter/material.dart';
import 'app_router.dart';
import 'app_theme.dart';

class CineScopeApp extends StatelessWidget {
  const CineScopeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettingsTheme.instance,
      builder: (context, child) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'CineScope',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: AppSettingsTheme.themeMode,
          routerConfig: AppRouter.router,
        );
      },
    );
  }
}