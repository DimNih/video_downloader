import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/downloader/presentation/controllers/downloader_controller.dart';
import 'features/shell/presentation/screens/main_shell.dart';

class VidDropApp extends ConsumerWidget {
  const VidDropApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brandTheme = ref.watch(brandThemeProvider);
    final activeTheme = AppTheme.fromBrand(brandTheme);

    return MaterialApp(
      title: 'VidDrop Studio',
      debugShowCheckedModeBanner: false,
      theme: activeTheme,
      darkTheme: activeTheme,
      themeMode: brandTheme.isDark ? ThemeMode.dark : ThemeMode.light,
      home: const MainShell(),
    );
  }
}
