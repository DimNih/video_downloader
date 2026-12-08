import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:video_downloader/app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android 13 E2E: fetch TikTok video, download to device, verify history',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: VidDropApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Enter real TikTok URL
    final urlField = find.byType(TextField);
    expect(urlField, findsOneWidget);
    await tester.enterText(
      urlField,
      'https://www.tiktok.com/@tiktok/video/7106594312292453675',
    );
    await tester.pumpAndSettle();

    // Verify auto-detected TikTok platform badge
    expect(find.text('TikTok'), findsWidgets);

    // 2. Tap Ambil Video
    await tester.tap(find.text('Ambil Video'));
    await tester.pump();

    // Wait up to 20s for real network extraction
    for (int i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      if (find.text('Simpan ke Perangkat').evaluate().isNotEmpty) break;
    }

    expect(find.text('Simpan ke Perangkat'), findsOneWidget);

    // 3. Scroll down so Simpan ke Perangkat is inside viewport & tap it
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -450));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan ke Perangkat'));
    await tester.pump();

    // Wait up to 25s for real file download to Android 13 storage
    for (int i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      if (find.textContaining('Tersimpan di:').evaluate().isNotEmpty) break;
    }

    expect(find.textContaining('Tersimpan di:'), findsOneWidget);

    // 4. Switch to Riwayat tab and verify persisted entry
    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada riwayat unduhan'), findsNothing);
  });
}

