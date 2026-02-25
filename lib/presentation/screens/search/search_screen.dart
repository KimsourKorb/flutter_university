import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/university_model.dart';
import '../../../data/models/major_model.dart';
import '../../providers/search_provider.dart';
import '../../providers/favorite_provider.dart';
import '../universities/universities_detail.dart';
import '../majors/majors_detail.dart';

class SearchScreen extends ConsumerStatefulWidget {
  /// 0 = Universities tab, 1 = Majors tab
  final int initialTab;

  /// Pre-fill the search field and run a search immediately
  final String? initialQuery;

  const SearchScreen({Key? key, this.initialTab = 0, this.initialQuery})
      : super(key: key);

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
      if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
        _textController.text = widget.initialQuery!;
        ref.read(searchProvider.notifier).search(widget.initialQuery!);
      } else {
        ref.read(searchProvider.notifier).clear();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _textController.dispose();
    _focusNode.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    if (value.trim().isEmpty) {
      ref.read(searchProvider.notifier).clear();
      return;
    }
    // 400ms debounce — avoids firing on every keystroke
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        ref.read(searchProvider.notifier).search(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: _buildSearchField(),
      ),
      body: _buildBody(searchState),
    );
  }

  // ── Search field ──────────────────────────────────────────────────────────

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: TextField(
          controller: _textController,
          focusNode: _focusNode,
          onChanged: _onQueryChanged,
          style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Search universities, majors...',
            hintStyle:
                TextStyle(fontSize: 15, color: Colors.grey.shade400),
            prefixIcon:
                Icon(Icons.search, color: Colors.grey.shade400, size: 20),
            suffixIcon: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _textController,
              builder: (_, value, __) => value.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.close,
                          color: Colors.grey.shade400, size: 18),
                      onPressed: () {
                        _textController.clear();
                        ref.read(searchProvider.notifier).clear();
                      },
                    )
                  : const SizedBox.shrink(),
            ),
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 11),
          ),
        ),
      ),
    );
  }

  // ── Body ──────────────────────────────────────────────────────────────────

  Widget _buildBody(SearchState state) {
    if (!state.hasQuery) return _buildIdleView();
    if (state.isLoading) return _buildLoadingView();
    if (state.error != null) return _buildErrorView(state.error!);
    if (!state.hasResults) return _buildEmptyView(state.query);
    return _buildResults(state);
  }

  // ── Results with tabs ─────────────────────────────────────────────────────

  Widget _buildResults(SearchState state) {
    return Column(
      children: [
        // Result count + tab bar
        Container(
          color: Colors.white,
          child: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Text(
                      '${state.universities.length + state.majors.length} results for ',
                      style: TextStyle(
                          fontSize: 13, color: Colors.grey.shade500),
                    ),
                    Text(
                      '"${state.query}"',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              TabBar(
                controller: _tabController,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.primary,
                labelStyle:
                    const TextStyle(fontWeight: FontWeight.w600),
                tabs: [
                  Tab(text: 'Universities (${state.universities.length})'),
                  Tab(text: 'Majors (${state.majors.length})'),
                ],
              ),
            ],
          ),
        ),

        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildUniversityList(state.universities),
              _buildMajorList(state.majors),
            ],
          ),
        ),
      ],
    );
  }

  // ── University results ────────────────────────────────────────────────────

  Widget _buildUniversityList(List<UniversityModel> universities) {
    if (universities.isEmpty) {
      return _buildTabEmpty(
          icon: Icons.account_balance_outlined,
          message: 'No universities matched your search.');
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: universities.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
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
              UniversityDetailScreen(universityId: university.id),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Initials avatar
              Container(
                width: 52,
                height: 52,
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
                      fontSize: 15,
                    ),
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
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined,
                            size: 12, color: Colors.grey.shade500),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            university.city != null
                                ? '${university.city}, Cambodia'
                                : 'Cambodia',
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500),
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
                            color: Colors.amber.shade700,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Favorite button
              Consumer(
                builder: (context, ref, _) {
                  final favState =
                      ref.watch(favoritesProvider).valueOrNull;
                  final isSaved = favState != null
                      ? favState.universities
                          .any((u) => u.id == university.id)
                      : university.isFavorite;
                  return GestureDetector(
                    onTap: () => ref
                        .read(favoritesProvider.notifier)
                        .toggleUniversity(university),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        isSaved
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: isSaved
                            ? AppColors.error
                            : Colors.grey.shade400,
                        size: 20,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Major results ─────────────────────────────────────────────────────────

  Widget _buildMajorList(List<MajorModel> majors) {
    if (majors.isEmpty) {
      return _buildTabEmpty(
          icon: Icons.book_outlined,
          message: 'No majors matched your search.');
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: majors.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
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
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_categoryIcon(major.categoryName),
                    color: color, size: 24),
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
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _tag(label: major.categoryName, color: color),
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

              // Favorite button
              Consumer(
                builder: (context, ref, _) {
                  final favState =
                      ref.watch(favoritesProvider).valueOrNull;
                  final isSaved = favState != null
                      ? favState.majors.any((m) => m.id == major.id)
                      : major.isFavorite;
                  return GestureDetector(
                    onTap: () => ref
                        .read(favoritesProvider.notifier)
                        .toggleMajor(major),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        isSaved
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: isSaved
                            ? AppColors.error
                            : Colors.grey.shade400,
                        size: 20,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Idle / empty / loading / error states ─────────────────────────────────

  Widget _buildIdleView() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Try searching for',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              'Computer Science',
              'Medicine',
              'RUPP',
              'Business',
              'Engineering',
              'Law',
              'Norton University',
              'ITC',
            ]
                .map((suggestion) => GestureDetector(
                      onTap: () {
                        _textController.text = suggestion;
                        ref
                            .read(searchProvider.notifier)
                            .search(suggestion);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.07),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color:
                                  AppColors.primary.withOpacity(0.2)),
                        ),
                        child: Text(
                          suggestion,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingView() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, __) => Container(
        height: 80,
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
                  width: 52,
                  height: 52,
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
                        height: 13,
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

  Widget _buildEmptyView(String query) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          const Text(
            'No results found',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            'No universities or majors matched "$query"',
            style:
                TextStyle(color: Colors.grey.shade500, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(error,
              style: TextStyle(
                  color: Colors.grey.shade500, fontSize: 13),
              textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => ref
                .read(searchProvider.notifier)
                .search(_textController.text),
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

  Widget _buildTabEmpty(
      {required IconData icon, required String message}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(message,
              style: TextStyle(
                  color: Colors.grey.shade500, fontSize: 13),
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
    if (words.length >= 2)
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    return name
        .substring(0, name.length < 2 ? name.length : 2)
        .toUpperCase();
  }

  Color _categoryColor(String category) {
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

  IconData _categoryIcon(String category) {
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
}