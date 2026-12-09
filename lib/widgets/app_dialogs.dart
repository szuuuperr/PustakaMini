import 'package:flutter/material.dart';

// SEMENTARA: stub validasi ISBN; diganti core/utils/isbn_utils.dart saat integrasi.
import '../dev/isbn_utils_stub.dart';

/// Menampilkan dialog konfirmasi dua tombol (Batal bergaris dan Konfirmasi solid).
/// Mengembalikan `true` bila dikonfirmasi dan `false` bila dibatalkan atau ditutup.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Batal',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

/// Menampilkan dialog input ISBN manual dengan validasi ISBN-13 / konversi ISBN-10.
/// Mengembalikan ISBN yang sudah dinormalisasi jika valid, atau `null` jika dibatalkan.
Future<String?> showIsbnInputDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (_) => const _IsbnInputDialog(),
  );
}

class _IsbnInputDialog extends StatefulWidget {
  const _IsbnInputDialog();

  @override
  State<_IsbnInputDialog> createState() => _IsbnInputDialogState();
}

class _IsbnInputDialogState extends State<_IsbnInputDialog> {
  final _controller = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final normalized = normalizeIsbn(_controller.text);
    if (!isValidIsbn13(normalized)) {
      setState(() {
        _errorText = 'ISBN tidak valid';
      });
      return;
    }
    Navigator.pop(context, normalized);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ketik ISBN'),
      content: SingleChildScrollView(
        child: TextField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: 'ISBN',
            helperText: '13 digit, diawali 978 atau 979.',
            errorText: _errorText,
          ),
          onChanged: (_) {
            if (_errorText != null) {
              setState(() {
                _errorText = null;
              });
            }
          },
          onSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          onPressed: _submit,
          child: const Text('Cari'),
        ),
      ],
    );
  }
}
