import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
        title: const Text('About',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // App identity card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.school_rounded,
                      color: Colors.white, size: 40),
                ),
                const SizedBox(height: 16),
                const Text(
                  AppStrings.appName,
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  'Version 1.0.0',
                  style: TextStyle(
                      fontSize: 13, color: Colors.grey.shade500),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Made for Cambodia 🇰🇭',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Mission
          _card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.flag_outlined,
                            color: AppColors.primary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Text('Our Mission',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Cambodia University Guide helps students discover universities and majors across Cambodia. Our goal is to make higher education information accessible to every student — in one place, for free.',
                    style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        height: 1.6),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Stats row
          Row(
            children: [
              Expanded(
                  child: _statCard(
                      '22+', 'Universities', Icons.account_balance_outlined)),
              const SizedBox(width: 12),
              Expanded(
                  child: _statCard(
                      '20+', 'Majors', Icons.book_outlined)),
              const SizedBox(width: 12),
              Expanded(
                  child: _statCard(
                      '8', 'Categories', Icons.category_outlined)),
            ],
          ),
          const SizedBox(height: 16),

          // Info links
          _card(
            child: Column(
              children: [
                _infoTile(
                  icon: Icons.info_outline,
                  iconColor: AppColors.primary,
                  title: 'App Version',
                  trailing: Text('1.0.0',
                      style: TextStyle(
                          color: Colors.grey.shade500, fontSize: 14)),
                ),
                Divider(height: 1, indent: 66, color: AppColors.border),
                _infoTile(
                  icon: Icons.description_outlined,
                  iconColor: const Color(0xFFE65100),
                  title: 'Terms & Conditions',
                  onTap: () {},
                ),
                Divider(height: 1, indent: 66, color: AppColors.border),
                _infoTile(
                  icon: Icons.privacy_tip_outlined,
                  iconColor: const Color(0xFF4527A0),
                  title: 'Privacy Policy',
                  onTap: () {},
                ),
                Divider(height: 1, indent: 66, color: AppColors.border),
                _infoTile(
                  icon: Icons.star_outline,
                  iconColor: Colors.amber.shade700,
                  title: 'Rate this App',
                  onTap: () {},
                ),
                Divider(height: 1, indent: 66, color: AppColors.border),
                _infoTile(
                  icon: Icons.share_outlined,
                  iconColor: const Color(0xFF00695C),
                  title: 'Share with Friends',
                  onTap: () {},
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          Center(
            child: Text(
              '© 2025 Cambodia University Guide\nAll rights reserved.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade400,
                  height: 1.6),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  Widget _statCard(String value, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  fontSize: 11, color: Colors.grey.shade500)),
        ],
      ),
    );
  }

  Widget _infoTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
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
          style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w500)),
      trailing: trailing ??
          (onTap != null
              ? Icon(Icons.arrow_forward_ios,
                  size: 14, color: Colors.grey.shade400)
              : null),
      onTap: onTap,
    );
  }
}