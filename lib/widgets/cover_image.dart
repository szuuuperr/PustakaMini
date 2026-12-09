import 'package:flutter/material.dart';

import '../dev/book_stub.dart';

/// Menampilkan sampul buku dari [Book.coverUrl] dengan sampul pengganti berwarna
/// dan berinisial di bawahnya ketika URL kosong, sedang dimuat, atau gagal dimuat.
class CoverImage extends StatelessWidget {
  const CoverImage({super.key, required this.book, this.width = 56});

  final Book book;
  final double width;

  static const List<Color> _coverPalette = [
    Color(0xFF2F4858),
    Color(0xFF8F5B12),
    Color(0xFF3F5B45),
    Color(0xFF6B3A4A),
  ];

  static const Color _coverTextColor = Color(0xFFFAF5EA);

  Color _pickBackgroundColor(String title) {
    final codeSum = title.codeUnits.fold<int>(0, (sum, unit) => sum + unit);
    return _coverPalette[codeSum % _coverPalette.length];
  }

  String _extractInitials(String title) {
    final words = title
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2);
    return words
        .map((word) => String.fromCharCode(word.runes.first).toUpperCase())
        .join();
  }

  String? _normalizedUrl(String? rawUrl) {
    final trimmed = rawUrl?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    if (trimmed.toLowerCase().startsWith('http://')) {
      return 'https://${trimmed.substring(7)}';
    }
    return trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final height = width * 1.5;
    final url = _normalizedUrl(book.coverUrl);
    final initials = _extractInitials(book.title);
    final bgColor = _pickBackgroundColor(book.title);

    return Semantics(
      image: true,
      label: 'Sampul ${book.title}',
      child: ClipRRect(
        borderRadius: const BorderRadius.horizontal(
          left: Radius.circular(2),
          right: Radius.circular(4),
        ),
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: bgColor),
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 5,
                child: ColoredBox(color: Colors.black.withValues(alpha: 0.22)),
              ),
              Positioned(
                left: 5 + width * 0.08,
                right: width * 0.08,
                bottom: width * 0.1,
                child: ExcludeSemantics(
                  child: Text(
                    initials,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: TextStyle(
                      fontFamily: 'Fraunces',
                      fontWeight: FontWeight.w600,
                      fontSize: width * 0.23,
                      height: 1.0,
                      color: _coverTextColor,
                    ),
                  ),
                ),
              ),
              if (url != null)
                Image.network(
                  url,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
