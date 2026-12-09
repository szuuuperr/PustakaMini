import 'package:flutter/material.dart';

/// Indikator status ketersediaan buku dengan pembeda bentuk titik dan teks.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.isBorrowed});

  final bool isBorrowed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = isBorrowed
        ? colorScheme.onSurfaceVariant
        : colorScheme.onSurface;
    final label = isBorrowed ? 'Dipinjam' : 'Tersedia';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 9,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isBorrowed ? null : color,
              border: isBorrowed ? Border.all(color: color, width: 1.5) : null,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
