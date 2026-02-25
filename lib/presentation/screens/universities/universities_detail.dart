import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/university_model.dart';
import '../../providers/university_provider.dart';
import '../majors/majors_detail.dart';

class UniversityDetailScreen extends ConsumerWidget {
  final int universityId;

  const UniversityDetailScreen({Key? key, required this.universityId})
      : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncUniversity = ref.watch(universityDetailProvider(universityId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: asyncUniversity.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _buildError(context, ref),
        data: (university) => _buildContent(context, ref, university),
      ),
    );
  }

  Widget _buildError(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('Failed to load university details.',
              style: TextStyle(color: Colors.grey.shade500)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => ref.invalidate(universityDetailProvider(universityId)),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, UniversityModel university) {
    final isPublic = university.type == 'public';
    final accentColor = isPublic ? AppColors.primary : Colors.deepPurple;

    return CustomScrollView(
      slivers: [
        // ── Hero App Bar ─────────────────────────────────────────────────────
        SliverAppBar(
          expandedHeight: 220,
          pinned: true,
          backgroundColor: accentColor,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: Icon(
                university.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: university.isFavorite ? Colors.red.shade300 : Colors.white,
              ),
              onPressed: () => ref
                  .read(universityDetailProvider(universityId).notifier)
                  .toggleFavorite(),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isPublic
                      ? [AppColors.primary.withOpacity(0.8), AppColors.primary]
                      : [Colors.deepPurple.shade300, Colors.deepPurple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 48),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        _getInitials(university.name),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      university.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // ── Body ─────────────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildQuickInfo(university, accentColor),
                const SizedBox(height: 20),

                // About
                _buildSection(
                  title: 'About',
                  child: Text(
                    university.description,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade700, height: 1.6),
                  ),
                ),
                const SizedBox(height: 20),

                // Majors offered
                _buildSection(
                  title: 'Majors Offered',
                  child: university.majors.isEmpty
                      ? Text(
                          'No majors listed for this university yet.',
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                        )
                      : Column(
                          children: university.majors
                              .map((m) => _majorTile(context, m, accentColor))
                              .toList(),
                        ),
                ),
                const SizedBox(height: 20),

                // Admission
                if (university.admissionRequirements != null)
                  _buildSection(
                    title: 'Admission Requirements',
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.checklist, color: AppColors.primary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            university.admissionRequirements!,
                            style: TextStyle(fontSize: 14, color: Colors.grey.shade700, height: 1.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (university.admissionRequirements != null) const SizedBox(height: 20),

                // Website
                if (university.website != null)
                  _buildSection(
                    title: 'Contact & Website',
                    child: Row(
                      children: [
                        Icon(Icons.language, color: AppColors.primary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            university.website!,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.primary,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.school),
                    label: const Text('Visit University Website'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _majorTile(BuildContext context, UniversityMajor major, Color accentColor) {
    final color = _categoryColor(major.categoryName);
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => MajorDetailScreen(majorId: major.id)),
      ),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_categoryIcon(major.categoryName), color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(major.name,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  const SizedBox(height: 2),
                  Text(
                    '${major.categoryName} • ${major.durationYears} years',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickInfo(UniversityModel university, Color accentColor) {
    return Row(
      children: [
        _buildInfoChip(
          icon: Icons.location_on,
          label: university.city ?? university.country,
          color: Colors.blue,
        ),
        const SizedBox(width: 8),
        _buildInfoChip(
          icon: Icons.star,
          label: university.ranking != null
              ? 'Rank #${university.ranking!.toStringAsFixed(0)}'
              : 'Unranked',
          color: Colors.amber.shade700,
        ),
        const SizedBox(width: 8),
        _buildInfoChip(
          icon: university.type == 'public' ? Icons.account_balance : Icons.business,
          label: university.type[0].toUpperCase() + university.type.substring(1),
          color: accentColor,
        ),
      ],
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label, required Color color}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const Divider(height: 20),
          child,
        ],
      ),
    );
  }

  Color _categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'engineering': return const Color(0xFF1565C0);
      case 'science':     return const Color(0xFF2E7D32);
      case 'business':    return const Color(0xFFE65100);
      case 'arts':        return const Color(0xFF6A1B9A);
      default:            return AppColors.primary;
    }
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'engineering': return Icons.engineering_outlined;
      case 'science':     return Icons.science_outlined;
      case 'business':    return Icons.business_center_outlined;
      case 'arts':        return Icons.palette_outlined;
      default:            return Icons.book_outlined;
    }
  }

  String _getInitials(String name) {
    final words = name.trim().split(' ');
    if (words.length >= 2) return '${words[0][0]}${words[1][0]}'.toUpperCase();
    return name.substring(0, 2).toUpperCase();
  }
}