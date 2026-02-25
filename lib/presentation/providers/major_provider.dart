import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/major_model.dart';
import '../../core/network/dio_client.dart';

final majorsProvider =
    AsyncNotifierProvider<MajorsNotifier, List<MajorModel>>(MajorsNotifier.new);

class MajorsNotifier extends AsyncNotifier<List<MajorModel>> {
  @override
  Future<List<MajorModel>> build() => _fetch();

  Future<List<MajorModel>> _fetch({int? categoryId}) async {
    final params = <String, dynamic>{'with': 'universities'};
    if (categoryId != null) params['category_id'] = categoryId;

    final response = await DioClient.instance.get('/majors', queryParameters: params);

    final data = response.data['data'] as List? ?? response.data as List;
    return data
        .map((e) => MajorModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> filterByCategory(int? categoryId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(categoryId: categoryId));
  }
}

// Provider for a single major's detail (with its universities)
final majorDetailProvider =
    AsyncNotifierProviderFamily<MajorDetailNotifier, MajorModel, int>(
        MajorDetailNotifier.new);

class MajorDetailNotifier extends FamilyAsyncNotifier<MajorModel, int> {
  @override
  Future<MajorModel> build(int arg) => _fetch(arg);

  Future<MajorModel> _fetch(int id) async {
    final response = await DioClient.instance.get('/majors/$id');
    final data = response.data['data'] ?? response.data;
    return MajorModel.fromJson(data as Map<String, dynamic>);
  }
}