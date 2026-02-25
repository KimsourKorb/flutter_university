import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/models/university_model.dart';
import '../../../data/models/major_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../universities/universities_detail.dart';
import '../majors/majors_detail.dart';

class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    if (authState.isGuest) {
      return _buildGuestView();
    }

    final asyncFavorites = ref.watch(favoritesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppStrings.favorites,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            asyncFavorites.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (f) => Text(
                '${f.universities.length + f.majors.length} saved',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
        actions: [
          asyncFavorites.whenOrNull(
                data: (_) => IconButton(
                  icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
                  onPressed: () => ref.read(favoritesProvider.notifier).refresh(),
                ),
              ) ??
              const SizedBox.shrink(),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: asyncFavorites.when(
            loading: () => TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              tabs: const [
                Tab(text: AppStrings.universities),
                Tab(text: AppStrings.majors),
              ],
            ),
            error: (_, __) => TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              tabs: const [
                Tab(text: AppStrings.universities),
                Tab(text: AppStrings.majors),
              ],
            ),
            data: (f) => TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              tabs: [
                Tab(text: 'Universities (${f.universities.length})'),
                Tab(text: 'Majors (${f.majors.length})'),
              ],
            ),
          ),
        ),
      ),
      body: asyncFavorites.when(
        loading: () => _buildSkeletonList(),
        error: (_, __) => _buildErrorState(),
        data: (favorites) => TabBarView(
          controller: _tabController,
          children: [
            _buildUniversitiesList(favorites.universities),
            _buildMajorsList(favorites.majors),
          ],
        ),
      ),
    );
  }

  // ── Universities tab ──────────────────────────────────────────────────────

  Widget _buildUniversitiesList(List<UniversityModel> universities) {
    if (universities.isEmpty) {
      return _buildEmptyState(
        icon: Icons.account_balance_outlined,
        title: 'No saved universities',
        subtitle: 'Tap the heart on any university to save it here.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: universities.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _buildUniversityCard(universities[i]),
    );
  }

  Widget _buildUniversityCard(UniversityModel university) {
    final isPublic = university.type == 'public';
    final color = isPublic ? AppColors.primary : Colors.deepPurple;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) =>
                UniversityDetailScreen(universityId: university.id)),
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
                offset: const Offset(0, 2))
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    _initials(university.name),
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      university.name,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined,
                            size: 13, color: Colors.grey.shade500),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            university.city != null
                                ? '${university.city}, Cambodia'
                                : 'Cambodia',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade500),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _tag(
                            label: isPublic ? 'Public' : 'Private',
                            color: color),
                        if (university.ranking != null) ...[
                          const SizedBox(width: 6),
                          _tag(
                              label:
                                  'Rank #${university.ranking!.toStringAsFixed(0)}',
                              color: Colors.amber.shade700),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.favorite, color: AppColors.error),
                onPressed: () => _confirmRemove(
                  title: 'Remove university?',
                  content:
                      'Remove "${university.name}" from your favorites?',
                  onConfirm: () => ref
                      .read(favoritesProvider.notifier)
                      .removeUniversity(university.id),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Majors tab ────────────────────────────────────────────────────────────

  Widget _buildMajorsList(List<MajorModel> majors) {
    if (majors.isEmpty) {
      return _buildEmptyState(
        icon: Icons.book_outlined,
        title: 'No saved majors',
        subtitle: 'Tap the heart on any major to save it here.',
      );
    }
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
            builder: (_) => MajorDetailScreen(majorId: major.id)),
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
                offset: const Offset(0, 2))
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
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
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      major.name,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${major.categoryName} • ${major.durationYears} years',
                      style: TextStyle(
                          fontSize: 13, color: Colors.grey.shade500),
                    ),
                    const SizedBox(height: 6),
                    _tag(label: major.categoryName, color: color),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.favorite, color: AppColors.error),
                onPressed: () => _confirmRemove(
                  title: 'Remove major?',
                  content: 'Remove "${major.name}" from your favorites?',
                  onConfirm: () => ref
                      .read(favoritesProvider.notifier)
                      .removeMajor(major.id),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Shared confirm dialog ─────────────────────────────────────────────────

  void _confirmRemove({
    required String title,
    required String content,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  // ── Guest view ────────────────────────────────────────────────────────────

  Widget _buildGuestView() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          AppStrings.favorites,
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.favorite_border,
                    size: 48, color: AppColors.primary),
              ),
              const SizedBox(height: 24),
              const Text(
                AppStrings.signInToSaveFavorites,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.createAccountToSave,
                style:
                    TextStyle(fontSize: 14, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Skeleton ──────────────────────────────────────────────────────────────

  Widget _buildSkeletonList() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => Container(
        height: 88,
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
                      borderRadius: BorderRadius.circular(12))),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                        height: 14,
                        width: 180,
                        color: Colors.grey.shade200),
                    const SizedBox(height: 8),
                    Container(
                        height: 11,
                        width: 110,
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
          const Text('Failed to load favorites',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text('Check your connection and try again.',
              style:
                  TextStyle(color: Colors.grey.shade500, fontSize: 13)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => ref.invalidate(favoritesProvider),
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

  Widget _buildEmptyState(
      {required IconData icon,
      required String title,
      required String subtitle}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text(subtitle,
              style:
                  TextStyle(color: Colors.grey.shade500, fontSize: 13),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Widget _tag({required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
  }

  String _initials(String name) {
    final words = name.trim().split(' ');
    if (words.length >= 2) return '${words[0][0]}${words[1][0]}'.toUpperCase();
    return name.substring(0, name.length < 2 ? name.length : 2).toUpperCase();
  }

  Color _categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'engineering':            return const Color(0xFF1565C0);
      case 'information technology': return const Color(0xFF0277BD);
      case 'science':                return const Color(0xFF2E7D32);
      case 'business':               return const Color(0xFFE65100);
      case 'law':                    return const Color(0xFF4527A0);
      case 'health sciences':        return const Color(0xFFC62828);
      case 'education':              return const Color(0xFF00695C);
      case 'arts':                   return const Color(0xFF6A1B9A);
      default:                       return AppColors.primary;
    }
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'engineering':            return Icons.engineering_outlined;
      case 'information technology': return Icons.computer_outlined;
      case 'science':                return Icons.science_outlined;
      case 'business':               return Icons.business_center_outlined;
      case 'law':                    return Icons.gavel_outlined;
      case 'health sciences':        return Icons.local_hospital_outlined;
      case 'education':              return Icons.school_outlined;
      case 'arts':                   return Icons.palette_outlined;
      default:                       return Icons.book_outlined;
    }
  }
}