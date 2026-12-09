import 'package:flutter/material.dart';

/// Avatar lingkaran bergaris untuk menampilkan inisial nama pengguna.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.size = 72});

  final String name;
  final double size;

  String _extractInitials(String rawName) {
    final words = rawName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .toList();
    if (words.isEmpty) {
      return '?';
    }
    return words
        .map((word) => String.fromCharCode(word.runes.first).toUpperCase())
        .join();
  }

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final trimmedName = name.trim();
    final initials = _extractInitials(name);

    return Semantics(
      label: 'Avatar ${trimmedName.isEmpty ? 'Pengguna' : trimmedName}',
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: onSurface, width: 1.5),
        ),
        child: ExcludeSemantics(
          child: Text(
            initials,
            style: TextStyle(
              fontFamily: 'Fraunces',
              fontWeight: FontWeight.w600,
              fontSize: size * 0.36,
              height: 1.0,
              color: onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
