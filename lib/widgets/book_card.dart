import 'package:flutter/material.dart';

import '../dev/book_stub.dart';
import 'cover_image.dart';
import 'status_chip.dart';

/// Kartu buku yang dapat ditampilkan dalam tata letak daftar atau grid.
class BookCard extends StatelessWidget {
  const BookCard.list({
    super.key,
    required this.book,
    this.onTap,
    this.onToggleFavorite,
  }) : _isGrid = false;

  const BookCard.grid({
    super.key,
    required this.book,
    this.onTap,
    this.onToggleFavorite,
  }) : _isGrid = true;

  final Book book;
  final VoidCallback? onTap;
  final VoidCallback? onToggleFavorite;
  final bool _isGrid;

  @override
  Widget build(BuildContext context) {
    return _isGrid ? _buildGrid(context) : _buildList(context);
  }

  Widget _buildList(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CoverImage(book: book, width: 56),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    book.title,
                    style: textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    book.author,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  StatusChip(isBorrowed: book.isBorrowed),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _FavoriteButton(
              isFavorite: book.isFavorite,
              onPressed: onToggleFavorite,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  CoverImage(book: book, width: constraints.maxWidth),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: _FavoriteButton(
                      isFavorite: book.isFavorite,
                      onPressed: onToggleFavorite,
                      showBackdrop: true,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          Text(
            book.title,
            style: textTheme.titleMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            book.author,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          StatusChip(isBorrowed: book.isBorrowed),
        ],
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({
    required this.isFavorite,
    required this.onPressed,
    this.showBackdrop = false,
  });

  final bool isFavorite;
  final VoidCallback? onPressed;
  final bool showBackdrop;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final button = IconButton(
      onPressed: onPressed,
      tooltip: isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
      color: colorScheme.onSurface,
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      padding: EdgeInsets.zero,
      icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
    );

    if (!showBackdrop) {
      return SizedBox.square(dimension: 44, child: button);
    }

    return SizedBox.square(
      dimension: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.square(
            dimension: 40,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                shape: BoxShape.circle,
              ),
            ),
          ),
          button,
        ],
      ),
    );
  }
}
