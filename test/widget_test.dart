import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pustaka_mini/providers/settings_provider.dart';
import 'package:pustaka_mini/services/prefs_service.dart';
import 'package:pustaka_mini/widgets/status_chip.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('StatusChip menampilkan status ketersediaan buku', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: StatusChip(isBorrowed: false))),
    );

    expect(find.text('Tersedia'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: StatusChip(isBorrowed: true))),
    );

    expect(find.text('Dipinjam'), findsOneWidget);
  });

  test(
    'SettingsProvider menyimpan preferensi tema dan tampilan katalog',
    () async {
      SharedPreferences.setMockInitialValues({});
      await PrefsService().init();

      final provider = SettingsProvider();
      expect(provider.isDarkMode, isFalse);
      expect(provider.catalogView, CatalogView.list);

      provider.setDarkMode(true);
      provider.setCatalogView(CatalogView.grid);

      // Beri kesempatan penulisan SharedPreferences selesai.
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final reloaded = SettingsProvider();
      expect(reloaded.isDarkMode, isTrue);
      expect(reloaded.catalogView, CatalogView.grid);
    },
  );
}
