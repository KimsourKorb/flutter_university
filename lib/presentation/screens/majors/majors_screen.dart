import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/major_model.dart';
import '../../providers/major_provider.dart';
import '../../providers/favorite_provider.dart';
import '../search/search_screen.dart';
import 'majors_detail.dart';

class MajorsScreen extends ConsumerStatefulWidget {
  const MajorsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MajorsScreen> createState() => _MajorsScreenState();
}

class _MajorsScreenState extends ConsumerState<MajorsScreen> {
  String _selectedCategory = 'All';

  static const List<String> _categories = [
    'All',
    'Engineering',
    'Information Technology',
    'Business',
    'Science',
    'Law',
    'Health Sciences',
    'Education',
    'Arts',
  ];

  @override
  Widget build(BuildContext context) {
    final asyncMajors = ref.watch(majorsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Majors',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            asyncMajors.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (list) {
                final filtered = _filterList(list);
                return Text(
                  '${filtered.length} majors',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.normal,
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.textPrimary),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SearchScreen(initialTab: 1),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCategoryFilter(),
          Expanded(
            child: asyncMajors.when(
              loading: () => _buildSkeletonList(),
              error: (e, _) => _buildErrorState(),
              data: (majors) {
                final filtered = _filterList(majors);
                return filtered.isEmpty
                    ? _buildEmptyState()
                    : _buildList(filtered);
              },
            ),
          ),
        ],
      ),
    );
  }

  List<MajorModel> _filterList(List<MajorModel> majors) {
    if (_selectedCategory == 'All') return majors;
    return majors
        .where((m) =>
            m.categoryName.toLowerCase() == _selectedCategory.toLowerCase())
        .toList();
  }

  // ── Category filter chips ─────────────────────────────────────────────────

  Widget _buildCategoryFilter() {
    return Container(
      height: 48,
      color: Colors.white,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = _categories[i];
          final isActive = cat == _selectedCategory;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive ? AppColors.primary : Colors.grey.shade300,
                ),
              ),
              child: Text(
                cat,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight:
                      isActive ? FontWeight.w600 : FontWeight.normal,
                  color: isActive ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── List ──────────────────────────────────────────────────────────────────

  Widget _buildList(List<MajorModel> majors) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: majors.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _buildMajorCard(majors[i]),
    );
  }

  Widget _buildMajorCard(MajorModel major) {
    final color = _categoryColor(major.categoryName);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MajorDetailScreen(majorId: major.id),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Icon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_categoryIcon(major.categoryName),
                    color: color, size: 26),
              ),
              const SizedBox(width: 14),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      major.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${major.categoryName} • ${major.durationYears} years',
                      style: TextStyle(
                          fontSize: 13, color: Colors.grey.shade500),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _tag(
                          label: major.categoryName,
                          color: color,
                        ),
                        if (major.universities.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          _tag(
                            label:
                                '${major.universities.length} universities',
                            color: Colors.teal,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              GestureDetector(
                onTap: () => ref
                    .read(favoritesProvider.notifier)
                    .toggleMajor(major),
                child: Icon(
                  ref.watch(favoritesProvider).valueOrNull?.majors
                              .any((m) => m.id == major.id) ==
                          true
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: ref.watch(favoritesProvider).valueOrNull?.majors
                              .any((m) => m.id == major.id) ==
                          true
                      ? AppColors.error
                      : Colors.grey.shade400,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tag({required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
            fontSize: 11, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  // ── Skeleton ──────────────────────────────────────────────────────────────

  Widget _buildSkeletonList() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => Container(
        height: 90,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                        height: 14,
                        width: 160,
                        color: Colors.grey.shade200),
                    const SizedBox(height: 8),
                    Container(
                        height: 11,
                        width: 100,
                        color: Colors.grey.shade100),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Error & Empty ─────────────────────────────────────────────────────────

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          const Text('Failed to load majors',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text('Check your connection and try again.',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => ref.invalidate(majorsProvider),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.book_outlined, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          const Text('No majors found',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text('Try selecting a different category.',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Color _categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'engineering':           return const Color(0xFF1565C0);
      case 'information technology': return const Color(0xFF0277BD);
      case 'science':               return const Color(0xFF2E7D32);
      case 'business':              return const Color(0xFFE65100);
      case 'law':                   return const Color(0xFF4527A0);
      case 'health sciences':       return const Color(0xFFC62828);
      case 'education':             return const Color(0xFF00695C);
      case 'arts':                  return const Color(0xFF6A1B9A);
      default:                      return AppColors.primary;
    }
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'engineering':           return Icons.engineering_outlined;
      case 'information technology': return Icons.computer_outlined;
      case 'science':               return Icons.science_outlined;
      case 'business':              return Icons.business_center_outlined;
      case 'law':                   return Icons.gavel_outlined;
      case 'health sciences':       return Icons.local_hospital_outlined;
      case 'education':             return Icons.school_outlined;
      case 'arts':                  return Icons.palette_outlined;
      default:                      return Icons.book_outlined;
    }
  }
}