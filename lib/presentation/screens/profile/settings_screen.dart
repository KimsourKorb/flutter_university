import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';

// Simple local settings state (no backend needed)
final _notifUniversities = StateProvider<bool>((ref) => true);
final _notifMajors = StateProvider<bool>((ref) => true);
final _darkMode = StateProvider<bool>((ref) => false);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Settings',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary)),
      ),
      body: ListView(
        children: [
          // ── Notifications ───────────────────────────────────────────────
          _sectionHeader('Notifications'),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _buildToggle(
                  ref: ref,
                  icon: Icons.account_balance_outlined,
                  iconColor: AppColors.primary,
                  title: 'University Updates',
                  subtitle: 'New universities and admission info',
                  provider: _notifUniversities,
                ),
                _divider(),
                _buildToggle(
                  ref: ref,
                  icon: Icons.book_outlined,
                  iconColor: const Color(0xFF0277BD),
                  title: 'Major Updates',
                  subtitle: 'New majors and program changes',
                  provider: _notifMajors,
                ),
              ],
            ),
          ),

          // ── Appearance ──────────────────────────────────────────────────
          _sectionHeader('Appearance'),
          Container(
            color: Colors.white,
            child: _buildToggle(
              ref: ref,
              icon: Icons.dark_mode_outlined,
              iconColor: const Color(0xFF4527A0),
              title: 'Dark Mode',
              subtitle: 'Coming soon',
              provider: _darkMode,
              disabled: true,
            ),
          ),

          // ── Account ─────────────────────────────────────────────────────
          _sectionHeader('Account'),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _buildTile(
                  icon: Icons.lock_outline,
                  iconColor: const Color(0xFF00695C),
                  title: 'Change Password',
                  onTap: () => _showComingSoon(context),
                ),
                _divider(),
                _buildTile(
                  icon: Icons.language_outlined,
                  iconColor: const Color(0xFFE65100),
                  title: 'Language',
                  trailing: Text('English',
                      style: TextStyle(
                          color: Colors.grey.shade500, fontSize: 14)),
                  onTap: () => _showComingSoon(context),
                ),
                _divider(),
                _buildTile(
                  icon: Icons.delete_outline,
                  iconColor: AppColors.error,
                  title: 'Delete Account',
                  titleColor: AppColors.error,
                  onTap: () => _confirmDeleteAccount(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade500,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildToggle({
    required WidgetRef ref,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required StateProvider<bool> provider,
    bool disabled = false,
  }) {
    final value = ref.watch(provider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: disabled
                            ? Colors.grey.shade400
                            : AppColors.textPrimary)),
                Text(subtitle,
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade500)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: disabled
                ? null
                : (v) => ref.read(provider.notifier).state = v,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
    Color? titleColor,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(title,
          style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: titleColor ?? AppColors.textPrimary)),
      trailing: trailing ??
          Icon(Icons.arrow_forward_ios,
              size: 14, color: Colors.grey.shade400),
      onTap: onTap,
    );
  }

  Widget _divider() =>
      Divider(height: 1, indent: 68, color: AppColors.border);

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Coming soon')),
    );
  }

  void _confirmDeleteAccount(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Account'),
        content: const Text(
            'Are you sure you want to delete your account? This action cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}