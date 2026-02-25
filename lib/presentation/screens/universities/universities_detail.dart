import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/university_model.dart';
import '../../providers/university_provider.dart';
import '../../providers/favorite_provider.dart';
import '../majors/majors_detail.dart';

class UniversityDetailScreen extends ConsumerWidget {
  final int universityId;
  const UniversityDetailScreen({Key? key, required this.universityId})
      : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(universityDetailProvider(universityId));
    return Scaffold(
      backgroundColor: AppColors.background,
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => _buildError(context, ref),
        data: (u) => _buildContent(context, ref, u),
      ),
    );
  }

  // ── Error ──────────────────────────────────────────────────────────────────
  Widget _buildError(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.wifi_off, size: 56, color: Colors.grey.shade300),
        const SizedBox(height: 12),
        Text('Failed to load university.',
            style: TextStyle(color: Colors.grey.shade500)),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () =>
              ref.invalidate(universityDetailProvider(universityId)),
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white),
        ),
      ]),
    );
  }

  // ── Main content ───────────────────────────────────────────────────────────
  Widget _buildContent(
      BuildContext context, WidgetRef ref, UniversityModel u) {
    final isPublic = u.type == 'public';
    final accent = isPublic ? AppColors.primary : Colors.deepPurple;

    // Collect all images: cover first, then gallery
    final allImages = [
      if (u.coverImage != null) u.coverImage!,
      ...u.images,
    ];

    return CustomScrollView(
      slivers: [
        // ── Hero AppBar ──────────────────────────────────────────────────
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
          backgroundColor: accent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            Consumer(builder: (context, ref, _) {
              final saved = ref
                      .watch(favoritesProvider)
                      .valueOrNull
                      ?.universities
                      .any((x) => x.id == u.id) ??
                  u.isFavorite;
              return IconButton(
                icon: Icon(
                  saved ? Icons.favorite : Icons.favorite_border,
                  color: saved ? Colors.red.shade300 : Colors.white,
                ),
                onPressed: () => ref
                    .read(favoritesProvider.notifier)
                    .toggleUniversity(u),
              );
            }),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background:
                _buildHero(u, accent, allImages),
          ),
        ),

        // ── Body ────────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildQuickInfo(u, accent),
                const SizedBox(height: 20),

                // Gallery (only when there are 2+ images)
                if (allImages.length > 1) ...[
                  _buildSection(
                    title: 'Photos',
                    child: _buildGallery(context, allImages),
                  ),
                  const SizedBox(height: 20),
                ],

                // About
                _buildSection(
                  title: 'About',
                  child: Text(u.description,
                      style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                          height: 1.6)),
                ),
                const SizedBox(height: 20),

                // Majors
                _buildSection(
                  title: 'Majors Offered (${u.majors.length})',
                  child: u.majors.isEmpty
                      ? Text('No majors listed yet.',
                          style: TextStyle(
                              fontSize: 14, color: Colors.grey.shade500))
                      : Column(
                          children: u.majors
                              .map((m) => _majorTile(context, m, accent))
                              .toList()),
                ),
                const SizedBox(height: 20),

                // Admission
                if (u.admissionRequirements != null) ...[
                  _buildSection(
                    title: 'Admission Requirements',
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.checklist,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(u.admissionRequirements!,
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade700,
                                  height: 1.6)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Website
                if (u.website != null) ...[
                  _buildSection(
                    title: 'Contact & Website',
                    child: Row(children: [
                      Icon(Icons.language, color: AppColors.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(u.website!,
                            style: TextStyle(
                                fontSize: 14,
                                color: AppColors.primary,
                                decoration: TextDecoration.underline)),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 20),
                ],

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Visit University Website'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      textStyle: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold),
                    ),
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

  // ── Hero background ────────────────────────────────────────────────────────
  Widget _buildHero(
      UniversityModel u, Color accent, List<String> allImages) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Cover image or gradient fallback
        if (allImages.isNotEmpty)
          Image.network(
            allImages.first,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _gradientBg(accent),
          )
        else
          _gradientBg(accent),

        // Bottom scrim so text is readable
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
              stops: const [0.4, 1.0],
            ),
          ),
        ),

        // Logo + name at bottom
        Positioned(
          left: 16, right: 16, bottom: 20,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Logo box
              Container(
                width: 68, height: 68,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: u.logo != null
                      ? Image.network(u.logo!,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              _initialsWidget(u.name, accent))
                      : _initialsWidget(u.name, accent),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(u.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.location_on,
                          color: Colors.white70, size: 13),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          u.city != null
                              ? '${u.city}, Cambodia'
                              : 'Cambodia',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ]),
                    if (u.establishedYear != null) ...[
                      const SizedBox(height: 2),
                      Text('Est. ${u.establishedYear}',
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 11)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _gradientBg(Color accent) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [accent.withOpacity(0.85), accent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      );

  Widget _initialsWidget(String name, Color accent) {
    final words = name.trim().split(' ');
    final initials = words.length >= 2
        ? '${words[0][0]}${words[1][0]}'.toUpperCase()
        : name.substring(0, name.length < 2 ? name.length : 2).toUpperCase();
    return Container(
      color: accent.withOpacity(0.1),
      child: Center(
        child: Text(initials,
            style: TextStyle(
                color: accent,
                fontSize: 22,
                fontWeight: FontWeight.bold)),
      ),
    );
  }

  // ── Photo gallery ──────────────────────────────────────────────────────────
  Widget _buildGallery(BuildContext context, List<String> images) {
    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => _openViewer(context, images, i),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              images[i],
              width: 160, height: 120,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 160, height: 120,
                color: Colors.grey.shade200,
                child: Icon(Icons.image_outlined,
                    color: Colors.grey.shade400),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openViewer(
      BuildContext context, List<String> images, int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            _ImageViewer(images: images, initialIndex: index),
      ),
    );
  }

  // ── Major tile ─────────────────────────────────────────────────────────────
  Widget _majorTile(
      BuildContext context, UniversityMajor m, Color accent) {
    final color = _catColor(m.categoryName);
    return InkWell(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(
              builder: (_) => MajorDetailScreen(majorId: m.id))),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(_catIcon(m.categoryName), color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.name,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text('${m.categoryName} • ${m.durationYears} years',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade500)),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios,
              size: 12, color: Colors.grey.shade400),
        ]),
      ),
    );
  }

  // ── Quick info chips ───────────────────────────────────────────────────────
  Widget _buildQuickInfo(UniversityModel u, Color accent) {
    return Row(children: [
      _chip(Icons.location_on, u.city ?? u.country, Colors.blue),
      const SizedBox(width: 8),
      _chip(
        Icons.star,
        u.ranking != null
            ? 'Rank #${u.ranking!.toStringAsFixed(0)}'
            : 'Unranked',
        Colors.amber.shade700,
      ),
      const SizedBox(width: 8),
      _chip(
        u.type == 'public'
            ? Icons.account_balance
            : Icons.business,
        u.type[0].toUpperCase() + u.type.substring(1),
        accent,
      ),
    ]);
  }

  Widget _chip(IconData icon, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ]),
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
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary)),
          const Divider(height: 20),
          child,
        ],
      ),
    );
  }

  Color _catColor(String c) {
    switch (c.toLowerCase()) {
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

  IconData _catIcon(String c) {
    switch (c.toLowerCase()) {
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
}

// ── Full-screen image viewer ─────────────────────────────────────────────────
class _ImageViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;
  const _ImageViewer({required this.images, required this.initialIndex});

  @override
  State<_ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<_ImageViewer> {
  late PageController _ctrl;
  late int _current;

  @override
  void initState() {
    super.initState();
    _current = widget.initialIndex;
    _ctrl = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_current + 1} / ${widget.images.length}',
            style: const TextStyle(color: Colors.white70, fontSize: 14)),
      ),
      body: PageView.builder(
        controller: _ctrl,
        itemCount: widget.images.length,
        onPageChanged: (i) => setState(() => _current = i),
        itemBuilder: (_, i) => InteractiveViewer(
          child: Center(
            child: Image.network(
              widget.images[i],
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Icon(
                  Icons.broken_image_outlined,
                  color: Colors.white30, size: 64),
            ),
          ),
        ),
      ),
      bottomNavigationBar: widget.images.length > 1
          ? Container(
              height: 72,
              color: Colors.black,
              padding: const EdgeInsets.all(8),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: widget.images.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => _ctrl.animateToPage(i,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut),
                  child: Container(
                    width: 54, height: 54,
                    decoration: BoxDecoration(
                      border: Border.all(
                          color: i == _current
                              ? Colors.white
                              : Colors.transparent,
                          width: 2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.network(widget.images[i],
                          fit: BoxFit.cover),
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}