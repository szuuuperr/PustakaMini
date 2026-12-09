import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// SEMENTARA: stub AuthProvider, SettingsProvider, & DevPanelScreen; diganti saat integrasi.
import '../dev/auth_provider_stub.dart';
import '../dev/dev_panel_screen.dart';
import '../dev/settings_provider_stub.dart';
import '../widgets/user_avatar.dart';

/// Layar 10: Profil & Pengaturan — info pengguna serta preferensi tema dan tampilan katalog.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final settings = context.watch<SettingsProvider>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final displayName = user?.name ?? 'Pengguna';
    final displayEmail = user?.email ?? 'Belum masuk';

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: UserAvatar(name: displayName, size: 72)),
              const SizedBox(height: 16),
              Text(
                displayName,
                style: textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                displayEmail,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 24),
              Text(
                'TAMPILAN',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.4,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Mode gelap', style: textTheme.bodyLarge),
                value: settings.isDarkMode,
                onChanged: (value) =>
                    context.read<SettingsProvider>().setDarkMode(value),
              ),
              const SizedBox(height: 12),
              Text('Tampilan katalog', style: textTheme.bodyLarge),
              const SizedBox(height: 8),
              SegmentedButton<CatalogView>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment<CatalogView>(
                    value: CatalogView.grid,
                    label: Text('Grid'),
                  ),
                  ButtonSegment<CatalogView>(
                    value: CatalogView.list,
                    label: Text('List'),
                  ),
                ],
                selected: {settings.catalogView},
                onSelectionChanged: (selection) {
                  context.read<SettingsProvider>().setCatalogView(
                    selection.first,
                  );
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Pengaturan tersimpan di perangkat ini.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              if (kDebugMode) ...[
                const SizedBox(height: 24),
                const Divider(),
                // SEMENTARA: akses panel uji sementara, dihapus saat integrasi.
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.bug_report_outlined),
                  title: const Text('Alat uji (sementara)'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const DevPanelScreen(),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
