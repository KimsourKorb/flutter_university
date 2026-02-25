import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../data/models/university_model.dart';
import '../../data/models/major_model.dart';
import '../../core/network/dio_client.dart';

class FavoritesState {
  final List<UniversityModel> universities;
  final List<MajorModel> majors;

  const FavoritesState({
    this.universities = const [],
    this.majors = const [],
  });

  FavoritesState copyWith({
    List<UniversityModel>? universities,
    List<MajorModel>? majors,
  }) {
    return FavoritesState(
      universities: universities ?? this.universities,
      majors: majors ?? this.majors,
    );
  }
}

final favoritesProvider =
    AsyncNotifierProvider<FavoritesNotifier, FavoritesState>(
        FavoritesNotifier.new);

class FavoritesNotifier extends AsyncNotifier<FavoritesState> {
  @override
  Future<FavoritesState> build() => _fetch();

  Future<FavoritesState> _fetch() async {
    try {
      final response = await DioClient.instance.get('/favorites');
      final univList = response.data['universities'] as List? ?? [];
      final majorList = response.data['majors'] as List? ?? [];

      return FavoritesState(
        universities: univList
            .map((e) => UniversityModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        majors: majorList
            .map((e) => MajorModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } catch (_) {
      // If not logged in or network error, return empty — don't crash
      return const FavoritesState();
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch());
  }

  // ── Check helpers ─────────────────────────────────────────────────────────

  bool isUniversitySaved(int id) =>
      state.valueOrNull?.universities.any((u) => u.id == id) ?? false;

  bool isMajorSaved(int id) =>
      state.valueOrNull?.majors.any((m) => m.id == id) ?? false;

  // ── Toggle university ─────────────────────────────────────────────────────

  Future<void> toggleUniversity(UniversityModel university) async {
    // Wait for provider to finish loading before checking state
    if (state is AsyncLoading) await future;

    final current = state.valueOrNull ?? const FavoritesState();

    // Check BOTH the provider state AND the model's isFavorite as fallback
    final alreadySaved = current.universities.any((u) => u.id == university.id)
        || university.isFavorite;

    if (alreadySaved) {
      // Optimistic remove
      state = AsyncData(current.copyWith(
        universities:
            current.universities.where((u) => u.id != university.id).toList(),
      ));
      try {
        await DioClient.instance.delete(
          '/favorites/${university.id}',
          queryParameters: {'type': 'university'},
        );
      } on DioException catch (_) {
        state = AsyncData(current); // revert on failure
      }
    } else {
      // Optimistic add
      state = AsyncData(current.copyWith(
        universities: [
          ...current.universities,
          university.copyWith(isFavorite: true),
        ],
      ));
      try {
        await DioClient.instance.post('/favorites', data: {
          'type': 'university',
          'id': university.id,
        });
      } on DioException catch (_) {
        state = AsyncData(current); // revert on failure
      }
    }
  }

  // ── Toggle major ──────────────────────────────────────────────────────────

  Future<void> toggleMajor(MajorModel major) async {
    if (state is AsyncLoading) await future;

    final current = state.valueOrNull ?? const FavoritesState();

    final alreadySaved = current.majors.any((m) => m.id == major.id)
        || major.isFavorite;

    if (alreadySaved) {
      state = AsyncData(current.copyWith(
        majors: current.majors.where((m) => m.id != major.id).toList(),
      ));
      try {
        await DioClient.instance.delete(
          '/favorites/${major.id}',
          queryParameters: {'type': 'major'},
        );
      } on DioException catch (_) {
        state = AsyncData(current);
      }
    } else {
      state = AsyncData(current.copyWith(
        majors: [...current.majors, major.copyWith(isFavorite: true)],
      ));
      try {
        await DioClient.instance.post('/favorites', data: {
          'type': 'major',
          'id': major.id,
        });
      } on DioException catch (_) {
        state = AsyncData(current);
      }
    }
  }

  // ── Remove directly (favorites screen swipe/confirm) ─────────────────────

  Future<void> removeUniversity(int universityId) async {
    final current = state.valueOrNull ?? const FavoritesState();
    state = AsyncData(current.copyWith(
      universities:
          current.universities.where((u) => u.id != universityId).toList(),
    ));
    try {
      await DioClient.instance.delete(
        '/favorites/$universityId',
        queryParameters: {'type': 'university'},
      );
    } on DioException catch (_) {
      state = AsyncData(current);
    }
  }

  Future<void> removeMajor(int majorId) async {
    final current = state.valueOrNull ?? const FavoritesState();
    state = AsyncData(current.copyWith(
      majors: current.majors.where((m) => m.id != majorId).toList(),
    ));
    try {
      await DioClient.instance.delete(
        '/favorites/$majorId',
        queryParameters: {'type': 'major'},
      );
    } on DioException catch (_) {
      state = AsyncData(current);
    }
  }
}