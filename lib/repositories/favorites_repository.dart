import '../constants/api_constants.dart';
import '../services/api_service.dart';

abstract class FavoritesRepository {
  Future<List<dynamic>> getFavorites({
    required String branchId,
    required String customerId,
    required String email,
  });

  Future<bool> toggleFavorite({
    required String targetBranchId,
    required String branchId,
    required String customerId,
    required String customerEmail,
  });
}

class FavoritesRepositoryImpl implements FavoritesRepository {
  final ApiService _apiService;

  FavoritesRepositoryImpl({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  @override
  Future<List<dynamic>> getFavorites({
    required String branchId,
    required String customerId,
    required String email,
  }) async {
    try {
      final endpoint =
          '${ApiConstants.favoritesEndpoint}?branchId=${Uri.encodeComponent(branchId)}&customerId=${Uri.encodeComponent(customerId)}&email=${Uri.encodeComponent(email)}';
      final response = await _apiService.get(endpoint);

      if (response['data'] != null && response['data'] is List) {
        return response['data'] as List<dynamic>;
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  @override
  Future<bool> toggleFavorite({
    required String targetBranchId,
    required String branchId,
    required String customerId,
    required String customerEmail,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.favoritesToggleEndpoint,
        body: {
          'targetBranchId': targetBranchId,
          'branchId': branchId,
          'customerId': customerId,
          'customerEmail': customerEmail,
        },
      );

      return response['success'] == true;
    } catch (_) {
      return false;
    }
  }
}
