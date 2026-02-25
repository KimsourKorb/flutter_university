import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/models/university_model.dart';
import '../../../data/models/major_model.dart';
import '../../providers/university_provider.dart';
import '../../providers/major_provider.dart';
import '../../providers/favorite_provider.dart';
import '../search/search_screen.dart';
import '../universities/universities_screen.dart';
import '../universities/universities_detail.dart';
import '../majors/majors_detail.dart';
import '../majors/majors_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncUniversities = ref.watch(universitiesProvider);
    final asyncMajors = ref.watch(majorsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildSearchBar(context),
                  const SizedBox(height: 24),
                  _buildSectionHeader(AppStrings.categories),
                  const SizedBox(height: 12),
                  _buildCategoriesGrid(context),
                  const SizedBox(height: 24),
                  _buildSectionHeader(
                    'Universities in Cambodia',
                    onViewAll: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const UniversitiesScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  _buildCambodiaSubtitle(asyncUniversities),
                  const SizedBox(height: 12),
                  _buildFeaturedUniversities(context, ref, asyncUniversities),
                  const SizedBox(height: 24),
                  _buildSectionHeader(
                    AppStrings.popularMajors,
                    onViewAll: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MajorsScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildPopularMajors(context, asyncMajors),
                  const SizedBox(height: 16),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── App bar ─────────────────────────────────────────────────────────────────

  Widget _buildAppBar() {
    return SliverAppBar(
      floating: true,
      backgroundColor: Colors.white,
      elevation: 0,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.school, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.appName,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                AppStrings.appTagline,
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined,
              color: AppColors.textPrimary),
          onPressed: () {},
        ),
      ],
    );
  }

  // ── Search bar ──────────────────────────────────────────────────────────────

  Widget _buildSearchBar(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SearchScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(Icons.search, color: AppColors.primary),
            const SizedBox(width: 12),
            Text(
              AppStrings.searchPlaceholder,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.tune, color: AppColors.primary, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    'Filter',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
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

  // ── Section header ──────────────────────────────────────────────────────────

  Widget _buildSectionHeader(String title, {VoidCallback? onViewAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        if (onViewAll != null)
          GestureDetector(
            onTap: onViewAll,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppStrings.viewAll,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.arrow_forward_ios,
                      size: 11, color: AppColors.primary),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // ── Cambodia subtitle (count badge) ─────────────────────────────────────────

  Widget _buildCambodiaSubtitle(
      AsyncValue<List<UniversityModel>> asyncUniversities) {
    return Row(
      children: [
        // 🇰🇭 flag emoji
        const Text('🇰🇭', style: TextStyle(fontSize: 14)),
        const SizedBox(width: 6),
        asyncUniversities.when(
          loading: () => _shimmerLine(width: 120, height: 14),
          error: (_, __) => const SizedBox.shrink(),
          data: (universities) => Text(
            '${universities.length} accredited institutions',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
        ),
      ],
    );
  }

  // ── Categories grid ─────────────────────────────────────────────────────────

  Widget _buildCategoriesGrid(BuildContext context) {
    final categories = [
      {
        'name': 'Engineering',
        'icon': Icons.engineering_outlined,
        'color': const Color(0xFF1565C0),
        'categoryName': 'Engineering',
      },
      {
        'name': 'IT',
        'icon': Icons.computer_outlined,
        'color': const Color(0xFF0277BD),
        'categoryName': 'Information Technology',
      },
      {
        'name': 'Business',
        'icon': Icons.business_center_outlined,
        'color': const Color(0xFFE65100),
        'categoryName': 'Business',
      },
      {
        'name': 'Science',
        'icon': Icons.science_outlined,
        'color': const Color(0xFF2E7D32),
        'categoryName': 'Science',
      },
      {
        'name': 'Law',
        'icon': Icons.gavel_outlined,
        'color': const Color(0xFF4527A0),
        'categoryName': 'Law',
      },
      {
        'name': 'Health',
        'icon': Icons.local_hospital_outlined,
        'color': const Color(0xFFC62828),
        'categoryName': 'Health Sciences',
      },
      {
        'name': 'Education',
        'icon': Icons.school_outlined,
        'color': const Color(0xFF00695C),
        'categoryName': 'Education',
      },
      {
        'name': 'Arts',
        'icon': Icons.palette_outlined,
        'color': const Color(0xFF6A1B9A),
        'categoryName': 'Arts',
      },
    ];

    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final color = cat['color'] as Color;
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SearchScreen(
                  initialTab: 1,
                  initialQuery: cat['categoryName'] as String,
                ),
              ),
            ),
            child: Container(
              width: 80,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(cat['icon'] as IconData,
                        color: color, size: 24),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    cat['name'] as String,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

    // ── Featured universities (Cambodia) ────────────────────────────────────────

  Widget _buildFeaturedUniversities(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<UniversityModel>> asyncUniversities,
  ) {
    return SizedBox(
      height: 200,
      child: asyncUniversities.when(
        // ── skeleton shimmer while loading ──
        loading: () => ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: 4,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, __) => _buildUniversityCardSkeleton(),
        ),

        // ── error state with retry ──
        error: (error, _) => _buildFeaturedError(ref),

        // ── real data ──
        data: (universities) {
          if (universities.isEmpty) {
            return _buildEmptyState();
          }
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: universities.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              return _buildUniversityCard(context, universities[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildUniversityCard(BuildContext context, UniversityModel uni) {
    final isPublic = uni.type == 'public';
    final accentColor = isPublic ? AppColors.primary : Colors.deepPurple;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UniversityDetailScreen(universityId: uni.id),
        ),
      ),
      child: Container(
        width: 260,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header banner ──
            Container(
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    accentColor.withOpacity(0.75),
                    accentColor,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Stack(
                children: [
                  // Decorative circle
                  Positioned(
                    right: -16,
                    top: -16,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Initials avatar
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              _initials(uni.name),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                uni.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  height: 1.3,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Info row ──
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Row(
                children: [
                  Icon(Icons.location_on_outlined,
                      size: 13, color: Colors.grey.shade500),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      uni.city != null
                          ? '${uni.city}, Cambodia'
                          : 'Cambodia',
                      style: TextStyle(
                          fontSize: 12, color: Colors.grey.shade600),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            // ── Tags row ──
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  _buildTag(
                    label: isPublic ? 'Public' : 'Private',
                    color: accentColor,
                  ),
                  const SizedBox(width: 6),
                  if (uni.ranking != null)
                    _buildTag(
                      label: 'Rank #${uni.ranking!.toStringAsFixed(0)}',
                      color: Colors.amber.shade700,
                      icon: Icons.star,
                    ),
                  const Spacer(),
                  Consumer(
                    builder: (context, ref, _) {
                      final favState =
                          ref.watch(favoritesProvider).valueOrNull;
                      final isSaved = favState != null
                          ? favState.universities.any((u) => u.id == uni.id)
                          : uni.isFavorite;
                      return GestureDetector(
                        onTap: () => ref
                            .read(favoritesProvider.notifier)
                            .toggleUniversity(uni),
                        child: Icon(
                          isSaved ? Icons.favorite : Icons.favorite_border,
                          size: 16,
                          color: isSaved
                              ? AppColors.error
                              : Colors.grey.shade400,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // ── Established ──
            if (uni.establishedYear != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: Text(
                  'Est. ${uni.establishedYear}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag({
    required String label,
    required Color color,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: color),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ── Skeleton card for loading state ─────────────────────────────────────────

  Widget _buildUniversityCardSkeleton() {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header shimmer
          Container(
            height: 80,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _shimmerLine(width: 180, height: 14),
                const SizedBox(height: 8),
                _shimmerLine(width: 120, height: 12),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _shimmerLine(width: 54, height: 22),
                    const SizedBox(width: 6),
                    _shimmerLine(width: 54, height: 22),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _shimmerLine({required double width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }

  // ── Error state ──────────────────────────────────────────────────────────────

  Widget _buildFeaturedError(WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off_outlined, size: 40, color: Colors.grey.shade300),
          const SizedBox(height: 8),
          Text(
            'Could not load universities',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: () =>
                ref.invalidate(universitiesProvider),
            icon: Icon(Icons.refresh, size: 16, color: AppColors.primary),
            label: Text(
              'Retry',
              style: TextStyle(color: AppColors.primary, fontSize: 13),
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
          Icon(Icons.school_outlined, size: 40, color: Colors.grey.shade300),
          const SizedBox(height: 8),
          Text(
            'No universities found',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ── Popular majors ───────────────────────────────────────────────────────────

  Widget _buildPopularMajors(
      BuildContext context, AsyncValue<List<MajorModel>> asyncMajors) {
    return asyncMajors.when(
      loading: () => Column(
        children: List.generate(
          3,
          (_) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    _shimmerLine(width: 56, height: 56),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _shimmerLine(width: 140, height: 14),
                        const SizedBox(height: 8),
                        _shimmerLine(width: 90, height: 12),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      error: (_, __) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(Icons.cloud_off_outlined,
                color: Colors.grey.shade400, size: 24),
            const SizedBox(width: 12),
            Text('Could not load majors.',
                style: TextStyle(color: Colors.grey.shade500)),
          ],
        ),
      ),
      data: (majors) => Column(
        children: majors.take(5).map((major) {
          final color = _majorCategoryColor(major.categoryName);
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MajorDetailScreen(majorId: major.id),
              ),
            ),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_majorCategoryIcon(major.categoryName),
                        color: color, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          major.name,
                          style: const TextStyle(
                            fontSize: 14,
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
                              fontSize: 12, color: Colors.grey.shade500),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                major.categoryName,
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: color),
                              ),
                            ),
                            if (major.universities.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.teal.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${major.universities.length} universities',
                                  style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.teal),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios,
                      size: 12, color: Colors.grey.shade400),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Color _majorCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'engineering':             return const Color(0xFF1565C0);
      case 'information technology':  return const Color(0xFF0277BD);
      case 'science':                 return const Color(0xFF2E7D32);
      case 'business':                return const Color(0xFFE65100);
      case 'law':                     return const Color(0xFF4527A0);
      case 'health sciences':         return const Color(0xFFC62828);
      case 'education':               return const Color(0xFF00695C);
      case 'arts':                    return const Color(0xFF6A1B9A);
      default:                        return AppColors.primary;
    }
  }

  IconData _majorCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'engineering':             return Icons.engineering_outlined;
      case 'information technology':  return Icons.computer_outlined;
      case 'science':                 return Icons.science_outlined;
      case 'business':                return Icons.business_center_outlined;
      case 'law':                     return Icons.gavel_outlined;
      case 'health sciences':         return Icons.local_hospital_outlined;
      case 'education':               return Icons.school_outlined;
      case 'arts':                    return Icons.palette_outlined;
      default:                        return Icons.book_outlined;
    }
  }

    // ── Helpers ──────────────────────────────────────────────────────────────────

  String _initials(String name) {
    final words = name.trim().split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return name.substring(0, min(2, name.length)).toUpperCase();
  }

  int min(int a, int b) => a < b ? a : b;
}