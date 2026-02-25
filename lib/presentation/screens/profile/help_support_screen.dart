import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({Key? key}) : super(key: key);

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final Set<int> _expanded = {};

  static const List<Map<String, String>> _faqs = [
    {
      'q': 'How do I search for universities?',
      'a':
          'Use the search bar on the Home or Universities screen. You can search by university name, city, or keyword. Results are filtered live as you type.',
    },
    {
      'q': 'How do I save a university or major to favorites?',
      'a':
          'Tap the heart icon (♡) on any university or major card. The heart will turn red to confirm it has been saved. View all saved items in the Favorites tab.',
    },
    {
      'q': 'Can I use the app without creating an account?',
      'a':
          'Yes. You can continue as a Guest to browse universities and majors. However, features like Favorites and My Interests require a free account.',
    },
    {
      'q': 'How do I update my profile information?',
      'a':
          'Go to Profile → Edit Profile. You can update your name and phone number. Your email address cannot be changed after registration.',
    },
    {
      'q': 'What does "My Interests" do?',
      'a':
          'My Interests lets you select fields of study you care about. This helps personalise the majors and universities shown to you across the app.',
    },
    {
      'q': 'How do I filter universities by type?',
      'a':
          'On the Universities screen, use the Type filter to choose between All, Public, or Private institutions.',
    },
    {
      'q': 'What if the app shows an error?',
      'a':
          'Check your internet connection and try again. If the problem persists, contact us at support@cambodiauniversity.app.',
    },
  ];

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
        title: const Text('Help & Support',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Contact banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.primary.withOpacity(0.8)
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.support_agent,
                      color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Need help?',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                      SizedBox(height: 2),
                      Text('support@cambodiauniversity.app',
                          style: TextStyle(
                              color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Quick links
          _sectionHeader('Quick Links'),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _quickLink(
                  icon: Icons.email_outlined,
                  iconColor: AppColors.primary,
                  title: 'Email Support',
                  subtitle: 'support@cambodiauniversity.app',
                  onTap: () {},
                ),
                Divider(height: 1, indent: 66, color: AppColors.border),
                _quickLink(
                  icon: Icons.chat_bubble_outline,
                  iconColor: const Color(0xFF00695C),
                  title: 'Live Chat',
                  subtitle: 'Available 9am – 5pm',
                  onTap: () {},
                ),
                Divider(height: 1, indent: 66, color: AppColors.border),
                _quickLink(
                  icon: Icons.description_outlined,
                  iconColor: const Color(0xFFE65100),
                  title: 'Terms & Conditions',
                  subtitle: 'Read our terms of service',
                  onTap: () {},
                ),
                Divider(height: 1, indent: 66, color: AppColors.border),
                _quickLink(
                  icon: Icons.privacy_tip_outlined,
                  iconColor: const Color(0xFF4527A0),
                  title: 'Privacy Policy',
                  subtitle: 'How we handle your data',
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // FAQ
          _sectionHeader('Frequently Asked Questions'),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: _faqs.asMap().entries.map((e) {
                final idx = e.key;
                final faq = e.value;
                final isOpen = _expanded.contains(idx);
                final isLast = idx == _faqs.length - 1;

                return Column(
                  children: [
                    InkWell(
                      onTap: () => setState(() {
                        isOpen
                            ? _expanded.remove(idx)
                            : _expanded.add(idx);
                      }),
                      borderRadius: BorderRadius.vertical(
                        top: idx == 0
                            ? const Radius.circular(14)
                            : Radius.zero,
                        bottom: isLast && !isOpen
                            ? const Radius.circular(14)
                            : Radius.zero,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                faq['q']!,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isOpen
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            AnimatedRotation(
                              turns: isOpen ? 0.5 : 0,
                              duration:
                                  const Duration(milliseconds: 200),
                              child: Icon(Icons.keyboard_arrow_down,
                                  color: Colors.grey.shade400),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isOpen)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(
                            16, 0, 16, 14),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.03),
                          borderRadius: isLast
                              ? const BorderRadius.vertical(
                                  bottom: Radius.circular(14))
                              : BorderRadius.zero,
                        ),
                        child: Text(
                          faq['a']!,
                          style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                              height: 1.5),
                        ),
                      ),
                    if (!isLast)
                      Divider(
                          height: 1,
                          color: AppColors.border),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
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

  Widget _quickLink({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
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
      subtitle: Text(subtitle,
          style:
              TextStyle(fontSize: 12, color: Colors.grey.shade500)),
      trailing: Icon(Icons.arrow_forward_ios,
          size: 14, color: Colors.grey.shade400),
      onTap: onTap,
    );
  }
}