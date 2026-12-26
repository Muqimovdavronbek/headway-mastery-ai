import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/app_providers.dart';

/// Root MaterialApp configured with GoRouter and dynamic Dark/Light theme.
class HeadwayMasteryApp extends ConsumerWidget {
  const HeadwayMasteryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(
      userProgressProvider.select((s) => s.isDarkMode),
    );

    return MaterialApp.router(
      title: 'Headway Mastery AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: appRouter,
    );
  }
}
