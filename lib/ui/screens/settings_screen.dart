import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../providers/theme_provider.dart';
import '../../services/backup_service.dart';
import '../widgets/consistency_scaffold.dart';

final premiumProvider = StateProvider<bool>((ref) => false); // Monetization flag

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _appVersion = 'Loading...';
  String _lastBackup = 'Never';

  @override
  void initState() {
    super.initState();
    _loadMetadata();
  }

  Future<void> _loadMetadata() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final prefs = await SharedPreferences.getInstance();
    final dateStr = prefs.getString('last_backup_date');
    
    setState(() {
      _appVersion = '${packageInfo.version} (${packageInfo.buildNumber})';
      if (dateStr != null) {
         _lastBackup = DateFormat('MMM d, yyyy h:mm a').format(DateTime.parse(dateStr));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    final isPremium = ref.watch(premiumProvider);

    return ConsistencyScaffold(
      title: 'Settings',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!isPremium) ...[
             _buildGoPremiumCard(),
             const SizedBox(height: 24),
          ],
          _buildSectionHeader('Appearance'),
          SwitchListTile(
            title: Text('Dark Mode', style: GoogleFonts.outfit()),
            value: themeMode == ThemeMode.dark,
            onChanged: (val) {
              ref.read(themeProvider.notifier).toggleTheme();
            },
            secondary: const Icon(Icons.dark_mode),
            activeTrackColor: const Color(0xFF0D47A1),
          ),
          const Divider(),
          _buildSectionHeader('Data Management'),
          ListTile(
            title: Text('Export Summary to CSV', style: GoogleFonts.outfit()),
            subtitle: const Text('Export habit lists and streaks to Excel'),
            leading: const Icon(Icons.table_chart, color: Colors.green),
            onTap: () async {
              final path = await BackupService.exportToCSV();
              _showSnackbar(path != null ? 'Data exported to $path' : 'Export failed. Check permissions.');
            },
          ),
          ListTile(
            title: Text('Backup Data', style: GoogleFonts.outfit()),
            subtitle: Text('Export JSON to device. Last backup: $_lastBackup', style: const TextStyle(fontSize: 12)),
            leading: const Icon(Icons.backup, color: Color(0xFF0D47A1)),
            onTap: () async {
              final path = await BackupService.backupData();
              if (path != null) await _loadMetadata(); // Refresh last backup date
              _showSnackbar(path != null ? 'Backup saved to $path' : 'Backup failed');
            },
          ),
          ListTile(
            title: Text('Restore Data', style: GoogleFonts.outfit()),
            subtitle: const Text('Import habits from JSON file'),
            leading: const Icon(Icons.restore, color: Colors.orange),
            onTap: () async {
              final success = await BackupService.restoreData();
              _showSnackbar(success ? 'Data restored successfully' : 'Restore failed or cancelled');
            },
          ),
          const Divider(),
          _buildSectionHeader('About'),
          ListTile(
            title: Text('Consista v$_appVersion', style: GoogleFonts.outfit()),
            leading: const Icon(Icons.info),
          ),
          if (!isPremium) ...[
             const SizedBox(height: 32),
             const SizedBox.shrink(),
          ],
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  void _showSnackbar(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
       content: Text(text, style: GoogleFonts.outfit()),
       behavior: SnackBarBehavior.floating,
       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: GoogleFonts.outfit(
          fontWeight: FontWeight.bold,
          color: const Color(0xFF0D47A1),
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildGoPremiumCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.purple.shade700, Colors.deepPurple.shade900]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.purple.withValues(alpha: 0.2), blurRadius: 15, offset: const Offset(0, 8))]
      ),
      child: Row(
        children: [
          const Icon(Icons.diamond, color: Colors.white, size: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Go Premium', style: GoogleFonts.outfit(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Remove ads and unlock advanced analytics for full momentum.', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton(
            onPressed: () => ref.read(premiumProvider.notifier).state = true,
            style: ElevatedButton.styleFrom(
               backgroundColor: Colors.white, foregroundColor: Colors.deepPurple,
               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: Text('Upgrade', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }


}
