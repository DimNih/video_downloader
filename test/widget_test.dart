import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_downloader/app.dart';

void main() {
  testWidgets('VidDrop renders home screen, mode switcher, and history tab',
      (WidgetTester tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      const ProviderScope(
        child: VidDropApp(),
      ),
    );
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pumpAndSettle();

    expect(find.text('VidDrop Studio'), findsOneWidget);
    expect(find.text('Tempel'), findsOneWidget);
    expect(find.text('Ambil Video'), findsOneWidget);
    expect(find.text('Otomatis'), findsOneWidget);
    expect(find.text('Video HD'), findsOneWidget);
    expect(find.text('Audio'), findsOneWidget);
    expect(find.text('Cobalt'), findsOneWidget);

    // Switch to Riwayat tab
    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada riwayat unduhan'), findsOneWidget);

    // Switch back to Unduh tab and test theme switching (Cobalt -> Ember -> Paper)
    await tester.tap(find.text('Unduh'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cobalt'));
    await tester.pumpAndSettle();
  });
}
