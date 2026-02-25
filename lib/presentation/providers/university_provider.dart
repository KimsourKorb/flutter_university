import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../data/models/university_model.dart';
import '../../core/network/dio_client.dart';

final universitiesProvider =
    AsyncNotifierProvider<UniversitiesNotifier, List<UniversityModel>>(
        UniversitiesNotifier.new);

class UniversitiesNotifier extends AsyncNotifier<List<UniversityModel>> {
  @override
  Future<List<UniversityModel>> build() => _fetch();

  Future<List<UniversityModel>> _fetch({String? type}) async {
    final params = <String, dynamic>{'country': 'Cambodia'};
    if (type != null && type != 'All') params['type'] = type.toLowerCase();

    final response = await DioClient.instance.get(
      '/universities',
      queryParameters: params,
    );

    final raw = response.data['data'] as List;
    print('📦 universities count: ${raw.length}');

    final List<UniversityModel> result = [];
    for (int i = 0; i < raw.length; i++) {
      try {
        result.add(UniversityModel.fromJson(raw[i] as Map<String, dynamic>));
      } catch (e) {
        print('❌ Failed to parse university[$i]: $e');
        print('   Raw data: ${raw[i]}');
      }
    }
    print('✅ Parsed ${result.length}/${raw.length} universities');
    return result;
  }

  Future<void> applyFilters({String? type}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(type: type));
  }
}

final universityDetailProvider = AsyncNotifierProviderFamily<
    UniversityDetailNotifier, UniversityModel, int>(
  UniversityDetailNotifier.new,
);

class UniversityDetailNotifier
    extends FamilyAsyncNotifier<UniversityModel, int> {
  @override
  Future<UniversityModel> build(int arg) => _fetch(arg);

  Future<UniversityModel> _fetch(int id) async {
    final response = await DioClient.instance.get('/universities/$id');
    return UniversityModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> toggleFavorite() async {
    final current = state.valueOrNull;
    if (current == null) return;

    state = AsyncData(current.copyWith(isFavorite: !current.isFavorite));

    try {
      if (!current.isFavorite) {
        await DioClient.instance.post('/favorites', data: {
          'type': 'university',
          'id': arg,
        });
      } else {
        await DioClient.instance.delete(
          '/favorites/$arg',
          queryParameters: {'type': 'university'},
        );
      }
    } on DioException catch (_) {
      state = AsyncData(current);
    }
  }
}