import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../downloader/presentation/screens/home_screen.dart';
import '../../../history/presentation/screens/history_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  static const _screens = [
    HomeScreen(),
    HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;

        if (isWide) {
          // Cobalt-inspired 80px NavigationRail on Desktop / Tablet
          return Scaffold(
            backgroundColor: context.canvasColor,
            body: Row(
              children: [
                Container(
                  width: 82,
                  decoration: BoxDecoration(
                    color: context.surface1Color,
                    border: Border(
                      right: BorderSide(color: context.hairlineColor),
                    ),
                  ),
                  child: NavigationRail(
                    backgroundColor: Colors.transparent,
                    selectedIndex: _currentIndex,
                    onDestinationSelected: (i) =>
                        setState(() => _currentIndex = i),
                    labelType: NavigationRailLabelType.all,
                    indicatorColor: AppColors.primary.withValues(alpha: 0.16),
                    selectedIconTheme:
                        const IconThemeData(color: AppColors.primary),
                    unselectedIconTheme:
                        IconThemeData(color: context.inkSubtleColor),
                    selectedLabelTextStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                    unselectedLabelTextStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: context.inkSubtleColor,
                    ),
                    destinations: const [
                      NavigationRailDestination(
                        icon: Icon(Icons.download_outlined),
                        selectedIcon: Icon(Icons.download_rounded),
                        label: Text('Unduh'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.history_outlined),
                        selectedIcon: Icon(Icons.history_rounded),
                        label: Text('Riwayat'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: IndexedStack(
                    index: _currentIndex,
                    children: _screens,
                  ),
                ),
              ],
            ),
          );
        }

        // Mobile Bottom Navigation
        return Scaffold(
          backgroundColor: context.canvasColor,
          body: IndexedStack(
            index: _currentIndex,
            children: _screens,
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: context.surface1Color,
              border: Border(top: BorderSide(color: context.hairlineColor)),
            ),
            child: NavigationBar(
              height: 64,
              backgroundColor: Colors.transparent,
              elevation: 0,
              indicatorColor: AppColors.primary.withValues(alpha: 0.14),
              selectedIndex: _currentIndex,
              onDestinationSelected: (i) => setState(() => _currentIndex = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.download_outlined),
                  selectedIcon: Icon(Icons.download_rounded, color: AppColors.primary),
                  label: 'Unduh',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history_outlined),
                  selectedIcon: Icon(Icons.history_rounded, color: AppColors.primary),
                  label: 'Riwayat',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

