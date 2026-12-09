import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/routes.dart';
// SEMENTARA: stub AuthProvider; diganti saat integrasi.
import '../dev/auth_provider_stub.dart';
import 'user_avatar.dart';

/// Drawer navigasi utama pada layar Beranda.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final displayName = user?.name ?? 'Pengguna';
    final displayEmail = user?.email ?? 'Belum masuk';

    return Drawer(
      width: 300,
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UserAvatar(name: displayName, size: 52),
                    const SizedBox(height: 16),
                    Text(
                      displayName,
                      style: textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      displayEmail,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: Divider()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    ListTile(
                      minTileHeight: 52,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                      ),
                      leading: Icon(
                        Icons.home_outlined,
                        color: colorScheme.primary,
                      ),
                      title: Text(
                        'Beranda',
                        style: textTheme.bodyLarge?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      selected: true,
                      onTap: () => Navigator.pop(context),
                    ),
                    ListTile(
                      minTileHeight: 52,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                      ),
                      leading: Icon(
                        Icons.favorite_border,
                        color: colorScheme.onSurface,
                      ),
                      title: Text(
                        'Favorit & Dipinjam',
                        style: textTheme.bodyLarge,
                      ),
                      onTap: () {
                        final navigator = Navigator.of(context);
                        navigator.pop();
                        navigator.pushNamed(AppRoutes.collection);
                      },
                    ),
                    ListTile(
                      minTileHeight: 52,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                      ),
                      leading: Icon(
                        Icons.person_outline,
                        color: colorScheme.onSurface,
                      ),
                      title: Text(
                        'Profil & Pengaturan',
                        style: textTheme.bodyLarge,
                      ),
                      onTap: () {
                        final navigator = Navigator.of(context);
                        navigator.pop();
                        navigator.pushNamed(AppRoutes.profile);
                      },
                    ),
                  ],
                ),
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      minTileHeight: 52,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                      ),
                      leading: Icon(Icons.logout, color: colorScheme.primary),
                      title: Text(
                        'Keluar',
                        style: textTheme.bodyLarge?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () async {
                        final navigator = Navigator.of(context);
                        final auth = context.read<AuthProvider>();
                        navigator.pop();
                        await auth.signOut();
                        navigator.pushNamedAndRemoveUntil(
                          AppRoutes.login,
                          (_) => false,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
