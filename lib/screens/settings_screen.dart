import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle('Tampilan'),
          SwitchListTile(
            value: false,
            onChanged: (_) {
              // TODO: Implement dark mode toggle
            },
            title: const Text('Mode Gelap (Coming Soon)'),
            subtitle: const Text('Pengaturan tema akan tersedia di versi berikutnya'),
            secondary: const Icon(Icons.dark_mode),
          ),
          const SizedBox(height: 16),
          _buildSectionTitle('Keamanan'),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Ubah PIN / Password (Coming Soon)'),
            subtitle: const Text('Fitur ini akan tersedia di versi berikutnya'),
            onTap: () {},
          ),
          const SizedBox(height: 16),
          _buildSectionTitle('Lainnya'),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Bahasa'),
            subtitle: const Text('Indonesia'),
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }
}
