import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/major_model.dart';
import '../../providers/major_provider.dart';
import '../universities/universities_detail.dart';

class MajorDetailScreen extends ConsumerWidget {
  final int majorId;

  const MajorDetailScreen({Key? key, required this.majorId}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncMajor = ref.watch(majorDetailProvider(majorId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: asyncMajor.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _buildError(ref),
        data: (major) => _buildContent(context, major),
      ),
    );
  }

  Widget _buildError(WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('Failed to load major details.',
              style: TextStyle(color: Colors.grey.shade500)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => ref.invalidate(majorDetailProvider(majorId)),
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

  Widget _buildContent(BuildContext context, MajorModel major) {
    final categoryColor = _categoryColor(major.categoryName);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 200,
          pinned: true,
          backgroundColor: categoryColor,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [categoryColor.withOpacity(0.8), categoryColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 48),
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(_categoryIcon(major.categoryName),
                        color: Colors.white, size: 36),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      major.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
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

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _chip(icon: Icons.category_outlined, label: major.categoryName, color: categoryColor),
                    const SizedBox(width: 8),
                    _chip(icon: Icons.schedule, label: '${major.durationYears} years', color: Colors.teal),
                    const SizedBox(width: 8),
                    _chip(icon: Icons.account_balance_outlined, label: '${major.universities.length} universities', color: Colors.orange),
                  ],
                ),
                const SizedBox(height: 20),
                _section(
                  title: 'About this Major',
                  child: Text(
                    major.description,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade700, height: 1.6),
                  ),
                ),
                const SizedBox(height: 20),
                _section(
                  title: 'Universities Offering This Major',
                  child: major.universities.isEmpty
                      ? Text('No universities linked yet.',
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade500))
                      : Column(
                          children: major.universities
                              .map((u) => _universityTile(context, u))
                              .toList(),
                        ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _universityTile(BuildContext context, MajorUniversity u) {
    final isPublic = u.type == 'public';
    final color = isPublic ? AppColors.primary : Colors.deepPurple;
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => UniversityDetailScreen(universityId: u.id)),
      ),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // Cover image thumbnail with logo overlay
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                  child: u.coverImage != null
                      ? Image.network(
                          u.coverImage!,
                          width: 90, height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _uniImageFallback(u.name, color),
                        )
                      : _uniImageFallback(u.name, color),
                ),
                // Small logo badge
                if (u.logo != null)
                  Positioned(
                    bottom: 4, right: 4,
                    child: Container(
                      width: 26, height: 26,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 4)],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.network(u.logo!, fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const SizedBox()),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(u.name,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Row(children: [
                      Icon(Icons.location_on, size: 11, color: Colors.grey.shade400),
                      const SizedBox(width: 2),
                      Text(
                        u.city != null ? '${u.city}, Cambodia' : 'Cambodia',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                      ),
                    ]),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isPublic ? 'Public' : 'Private',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }

  Widget _uniImageFallback(String name, Color color) {
    final words = name.trim().split(' ');
    final initials = words.length >= 2
        ? '${words[0][0]}${words[1][0]}'.toUpperCase()
        : name.substring(0, name.length < 2 ? name.length : 2).toUpperCase();
    return Container(
      width: 90, height: 80,
      color: color.withOpacity(0.1),
      child: Center(
        child: Text(initials,
            style: TextStyle(
                color: color, fontSize: 20, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _chip({required IconData icon, required String label, required Color color}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _section({required String title, required Widget child}) {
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
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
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

  String _initials(String name) {
    final words = name.trim().split(' ');
    if (words.length >= 2) return '${words[0][0]}${words[1][0]}'.toUpperCase();
    return name.substring(0, name.length < 2 ? name.length : 2).toUpperCase();
  }
}