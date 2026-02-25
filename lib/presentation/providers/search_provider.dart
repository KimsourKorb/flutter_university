import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/university_model.dart';
import '../../data/models/major_model.dart';
import '../../core/network/dio_client.dart';

class SearchState {
  final String query;
  final List<UniversityModel> universities;
  final List<MajorModel> majors;
  final bool isLoading;
  final String? error;

  const SearchState({
    this.query = '',
    this.universities = const [],
    this.majors = const [],
    this.isLoading = false,
    this.error,
  });

  bool get hasResults => universities.isNotEmpty || majors.isNotEmpty;
  bool get hasQuery => query.trim().isNotEmpty;

  SearchState copyWith({
    String? query,
    List<UniversityModel>? universities,
    List<MajorModel>? majors,
    bool? isLoading,
    String? error,
  }) {
    return SearchState(
      query: query ?? this.query,
      universities: universities ?? this.universities,
      majors: majors ?? this.majors,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

final searchProvider =
    StateNotifierProvider<SearchNotifier, SearchState>(
        (ref) => SearchNotifier());

class SearchNotifier extends StateNotifier<SearchState> {
  SearchNotifier() : super(const SearchState());

  Future<void> search(String query) async {
    final trimmed = query.trim();

    if (trimmed.isEmpty) {
      state = const SearchState();
      return;
    }

    state = state.copyWith(query: trimmed, isLoading: true, error: null);

    try {
      final response = await DioClient.instance
          .get('/search', queryParameters: {'q': trimmed});

      final univList = response.data['universities'] as List? ?? [];
      final majorList = response.data['majors'] as List? ?? [];

      state = state.copyWith(
        isLoading: false,
        universities: univList
            .map((e) => UniversityModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        majors: majorList
            .map((e) => MajorModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Search failed. Check your connection.',
      );
    }
  }

  void clear() {
    state = const SearchState();
  }
}