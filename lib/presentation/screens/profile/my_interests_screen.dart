import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';

class MyInterestsScreen extends ConsumerStatefulWidget {
  const MyInterestsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MyInterestsScreen> createState() =>
      _MyInterestsScreenState();
}

class _MyInterestsScreenState extends ConsumerState<MyInterestsScreen> {
  late Set<String> _selected;

  static const Map<String, List<Map<String, dynamic>>> _groups = {
    'Engineering & Technology': [
      {'label': 'Software Engineering',    'icon': Icons.code},
      {'label': 'Computer Science',        'icon': Icons.computer},
      {'label': 'Information Technology',  'icon': Icons.dns_outlined},
      {'label': 'Civil Engineering',       'icon': Icons.architecture},
      {'label': 'Electrical Engineering',  'icon': Icons.bolt_outlined},
      {'label': 'Mechanical Engineering',  'icon': Icons.settings_outlined},
    ],
    'Business & Economics': [
      {'label': 'Business Administration', 'icon': Icons.business_center_outlined},
      {'label': 'Accounting & Finance',    'icon': Icons.account_balance_outlined},
      {'label': 'Economics',               'icon': Icons.trending_up},
      {'label': 'Tourism & Hospitality',   'icon': Icons.hotel_outlined},
    ],
    'Health & Sciences': [
      {'label': 'Medicine',                'icon': Icons.local_hospital_outlined},
      {'label': 'Pharmacy',                'icon': Icons.medication_outlined},
      {'label': 'Nursing',                 'icon': Icons.favorite_border},
      {'label': 'Biology',                 'icon': Icons.biotech_outlined},
      {'label': 'Environmental Science',   'icon': Icons.eco_outlined},
    ],
    'Arts, Law & Social Sciences': [
      {'label': 'Law',                     'icon': Icons.gavel_outlined},
      {'label': 'International Relations', 'icon': Icons.public_outlined},
      {'label': 'Education',               'icon': Icons.school_outlined},
      {'label': 'English Language',        'icon': Icons.menu_book_outlined},
      {'label': 'Fine Arts',               'icon': Icons.palette_outlined},
      {'label': 'Agriculture',             'icon': Icons.grass_outlined},
    ],
  };

  @override
  void initState() {
    super.initState();
    final existing = ref.read(authProvider).user?.interests ?? [];
    _selected = Set<String>.from(existing);
  }

  Future<void> _save() async {
    final success = await ref
        .read(authProvider.notifier)
        .updateInterests(_selected.toList());
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Interests saved'),
            backgroundColor: AppColors.success),
      );
      Navigator.pop(context);
    } else {
      final error = ref.read(authProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error ?? 'Failed to save'),
            backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authProvider).isLoading;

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
        title: const Text('My Interests',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary)),
        actions: [
          TextButton(
            onPressed: isLoading ? null : _save,
            child: isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Save',
                    style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
          ),
        ],
      ),
      body: Column(
        children: [
          // Header banner
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Choose your areas of interest',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  "We'll personalise your recommendations based on your selection.",
                  style: TextStyle(
                      fontSize: 13, color: Colors.grey.shade500),
                ),
                const SizedBox(height: 10),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    key: ValueKey(_selected.length),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_selected.length} selected',
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: _groups.entries.map((entry) {
                return _buildGroup(entry.key, entry.value);
              }).toList(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: ElevatedButton(
            onPressed: isLoading ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                : const Text('Save Interests',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  Widget _buildGroup(
      String title, List<Map<String, dynamic>> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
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
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: items.asMap().entries.map((e) {
              final idx = e.key;
              final item = e.value;
              final label = item['label'] as String;
              final icon = item['icon'] as IconData;
              final isSelected = _selected.contains(label);
              final isLast = idx == items.length - 1;

              return Column(
                children: [
                  InkWell(
                    onTap: () => setState(() {
                      isSelected
                          ? _selected.remove(label)
                          : _selected.add(label);
                    }),
                    borderRadius: BorderRadius.vertical(
                      top: idx == 0
                          ? const Radius.circular(14)
                          : Radius.zero,
                      bottom: isLast
                          ? const Radius.circular(14)
                          : Radius.zero,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration:
                                const Duration(milliseconds: 200),
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                      .withOpacity(0.12)
                                  : Colors.grey.shade100,
                              borderRadius:
                                  BorderRadius.circular(10),
                            ),
                            child: Icon(icon,
                                size: 18,
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.grey.shade400),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          AnimatedContainer(
                            duration:
                                const Duration(milliseconds: 200),
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.grey.shade300,
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(Icons.check,
                                    size: 13, color: Colors.white)
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!isLast)
                    Divider(
                        height: 1,
                        indent: 66,
                        color: AppColors.border),
                ],
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}