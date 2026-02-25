import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';
import 'edit_profile_screen.dart';
import 'my_interests_screen.dart';
import 'settings_screen.dart';
import 'help_support_screen.dart';
import 'about_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          AppStrings.profile,
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Header card ───────────────────────────────────────────────
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              child: Column(
                children: [
                  // Avatar
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor:
                            AppColors.primary.withOpacity(0.1),
                        child: Text(
                          user?.initials ?? 'U',
                          style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary),
                        ),
                      ),
                      if (!authState.isGuest)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const EditProfileScreen()),
                            ),
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Colors.white, width: 2),
                              ),
                              child: const Icon(Icons.edit,
                                  color: Colors.white, size: 14),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Text(
                    user?.name ?? 'User',
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? '',
                    style: TextStyle(
                        fontSize: 14, color: Colors.grey.shade600),
                  ),

                  // Guest badge
                  if (authState.isGuest) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(20),
                        border:
                            Border.all(color: Colors.orange.shade200),
                      ),
                      child: Text(
                        AppStrings.guestMode,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.orange.shade700),
                      ),
                    ),
                  ],

                  // Interests chips (show if any)
                  if (!authState.isGuest &&
                      (user?.interests ?? []).isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: user!.interests
                          .take(4)
                          .map((interest) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.primary
                                      .withOpacity(0.08),
                                  borderRadius:
                                      BorderRadius.circular(20),
                                ),
                                child: Text(
                                  interest,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w500),
                                ),
                              ))
                          .toList(),
                    ),
                  ],

                  const SizedBox(height: 16),

                  if (!authState.isGuest)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const EditProfileScreen()),
                        ),
                        icon: const Icon(Icons.edit_outlined,
                            size: 18),
                        label: const Text(AppStrings.editProfile),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(
                              color: AppColors.primary),
                          padding: const EdgeInsets.symmetric(
                              vertical: 10),
                          shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ── Menu options ──────────────────────────────────────────────
            Container(
              color: Colors.white,
              child: Column(
                children: [
                  if (!authState.isGuest) ...[
                    _buildOption(
                      context,
                      icon: Icons.interests_outlined,
                      color: const Color(0xFF0277BD),
                      title: AppStrings.myInterests,
                      subtitle: user?.interests.isEmpty ?? true
                          ? 'Not set yet'
                          : '${user!.interests.length} interests selected',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                const MyInterestsScreen()),
                      ),
                    ),
                    Divider(
                        height: 1,
                        indent: 68,
                        color: AppColors.border),
                  ],
                  _buildOption(
                    context,
                    icon: Icons.settings_outlined,
                    color: const Color(0xFF00695C),
                    title: AppStrings.settings,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SettingsScreen()),
                    ),
                  ),
                  Divider(
                      height: 1, indent: 68, color: AppColors.border),
                  _buildOption(
                    context,
                    icon: Icons.help_outline,
                    color: const Color(0xFFE65100),
                    title: AppStrings.helpSupport,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              const HelpSupportScreen()),
                    ),
                  ),
                  Divider(
                      height: 1, indent: 68, color: AppColors.border),
                  _buildOption(
                    context,
                    icon: Icons.info_outline,
                    color: const Color(0xFF4527A0),
                    title: AppStrings.aboutApp,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AboutScreen()),
                    ),
                  ),
                  Divider(
                      height: 1, indent: 68, color: AppColors.border),
                  _buildOption(
                    context,
                    icon: Icons.logout,
                    color: AppColors.error,
                    title: authState.isGuest
                        ? AppStrings.exitGuestMode
                        : AppStrings.logout,
                    isDestructive: true,
                    onTap: () =>
                        _showLogoutDialog(context, ref, authState.isGuest),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color:
              isDestructive ? AppColors.error : AppColors.textPrimary,
        ),
      ),
      subtitle: subtitle != null
          ? Text(subtitle,
              style: TextStyle(
                  fontSize: 12, color: Colors.grey.shade500))
          : null,
      trailing: Icon(Icons.arrow_forward_ios,
          size: 14, color: Colors.grey.shade400),
      onTap: onTap,
    );
  }

  void _showLogoutDialog(
      BuildContext context, WidgetRef ref, bool isGuest) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: Text(
            isGuest ? AppStrings.exitGuestTitle : AppStrings.logoutTitle),
        content: Text(isGuest
            ? AppStrings.exitGuestMessage
            : AppStrings.logoutMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authProvider.notifier).logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(isGuest ? 'Exit' : AppStrings.logout),
          ),
        ],
      ),
    );
  }
}