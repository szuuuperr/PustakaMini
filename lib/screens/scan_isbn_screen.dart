import 'package:flutter/material.dart';

/// Placeholder uji sementara untuk Pindai ISBN.
/// Diganti layar pindai kamera sebenarnya pada langkah berikutnya.
class ScanIsbnScreen extends StatelessWidget {
  const ScanIsbnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pindai ISBN (simulasi)')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Pilih hasil pindai simulasi untuk menguji alur Tambah buku.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, '9780735211292'),
                child: const Text('Simulasi: Atomic Habits'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, '9781234567897'),
                child: const Text('Simulasi: ISBN tidak ditemukan'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, '9780132350884'),
                child: const Text('Simulasi: ISBN duplikat'),
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
