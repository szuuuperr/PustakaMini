// SEMENTARA: dihapus saat integrasi; diganti kelas asli Orang 2/3.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'book_provider_stub.dart';
import 'widget_gallery_screen.dart';

/// Panel uji sementara untuk memicu state galat, kosong, sinkronisasi,
/// serta membuka Galeri widget dari halaman Profil saat mode debug.
class DevPanelScreen extends StatelessWidget {
  const DevPanelScreen({super.key});

  void _showFeedback(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final bookProvider = context.watch<BookProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Alat uji (sementara)')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const WidgetGalleryScreen(),
                    ),
                  );
                },
                child: const Text('Galeri widget (sementara)'),
              ),
              const SizedBox(height: 28),
              Text(
                'SIMULASI DATA',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.4,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  final provider = context.read<BookProvider>();
                  provider.debugFailNextLoad();
                  provider.refresh();
                  _showFeedback(
                    context,
                    'Simulasi gagal memuat dipicu. Kembali ke Beranda atau Koleksi untuk melihatnya.',
                  );
                },
                child: const Text('Gagal memuat'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  context.read<BookProvider>().debugClear();
                  _showFeedback(context, 'Daftar buku dikosongkan.');
                },
                child: const Text('Daftar kosong'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  context.read<BookProvider>().debugRestore();
                  _showFeedback(context, 'Data buku palsu dipulihkan.');
                },
                child: const Text('Pulihkan data'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  context.read<BookProvider>().debugFailNextWrite();
                  _showFeedback(
                    context,
                    'Operasi tulis berikutnya akan gagal.',
                  );
                },
                child: const Text('Gagal menyimpan (operasi tulis berikutnya)'),
              ),
              const SizedBox(height: 20),
              Text(
                'Status sinkronisasi',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 8),
              SegmentedButton<SyncState>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment<SyncState>(
                    value: SyncState.synced,
                    label: Text('Tersinkron'),
                  ),
                  ButtonSegment<SyncState>(
                    value: SyncState.pending,
                    label: Text('Menunggu'),
                  ),
                  ButtonSegment<SyncState>(
                    value: SyncState.offline,
                    label: Text('Offline'),
                  ),
                ],
                selected: {bookProvider.syncState},
                onSelectionChanged: (selection) {
                  context.read<BookProvider>().debugSetSync(selection.first);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
