import '../constants/api_constants.dart';
import '../services/api_exception.dart';
import '../services/api_service.dart';

abstract class ReviewRepository {
  Future<List<dynamic>> getBranchReviews({
    required String branchId,
    int page = 1,
    int pageSize = 10,
  });

  Future<bool> submitReview({
    required String orderId,
    required String branchId,
    required String customerId,
    required String customerEmail,
    required int foodRating,
    required String comments,
    bool isPublic = true,
  });
}

class ReviewRepositoryImpl implements ReviewRepository {
  final ApiService _apiService;

  ReviewRepositoryImpl({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  @override
  Future<List<dynamic>> getBranchReviews({
    required String branchId,
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final endpoint =
          '${ApiConstants.branchReviewsEndpoint(branchId)}?page=$page&pageSize=$pageSize';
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
  Future<bool> submitReview({
    required String orderId,
    required String branchId,
    required String customerId,
    required String customerEmail,
    required int foodRating,
    required String comments,
    bool isPublic = true,
  }) async {
    try {
      final endpoint = ApiConstants.orderReviewEndpoint(orderId);
      final response = await _apiService.post(
        endpoint,
        body: {
          'branchId': branchId,
          'customerId': customerId,
          'customerEmail': customerEmail,
          'foodRating': foodRating,
          'comments': comments,
          'isPublic': isPublic,
          'photos': [],
        },
      );

      return response['success'] == true;
    } on ApiException {
      rethrow;
    } catch (_) {
      return true;
    }
  }
}
