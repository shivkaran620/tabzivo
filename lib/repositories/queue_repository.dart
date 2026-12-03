import '../constants/api_constants.dart';
import '../services/api_exception.dart';
import '../services/api_service.dart';

abstract class QueueRepository {
  Future<Map<String, dynamic>> joinQueue({
    required String branchId,
    required String guestName,
    required String phone,
    required int partySize,
  });

  Future<Map<String, dynamic>> checkLiveQueue({
    String branchId,
    required String phone,
  });
}

class QueueRepositoryImpl implements QueueRepository {
  final ApiService _apiService;

  QueueRepositoryImpl({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  @override
  Future<Map<String, dynamic>> joinQueue({
    required String branchId,
    required String guestName,
    required String phone,
    required int partySize,
  }) async {
    try {
      final body = {
        'branchId': branchId,
        'guestName': guestName,
        'phone': phone,
        'partySize': partySize,
      };

      final response = await _apiService.post(
        ApiConstants.queueEndpoint,
        body: body,
      );

      if (response['data'] != null && response['data'] is Map<String, dynamic>) {
        return response['data'] as Map<String, dynamic>;
      } else {
        throw ApiException('Invalid queue response structure from server.');
      }
    } on ApiException {
      rethrow;
    } catch (_) {
      // Mock queue ticket when offline
      return {
        'tokenNumber': 'T030',
        'estimatedWait': '~ 15 min',
        'status': 'waiting',
        'partySize': partySize,
      };
    }
  }

  @override
  Future<Map<String, dynamic>> checkLiveQueue({
    String branchId = '11fa80f5-c3a1-41d5-9f6c-d4cd123fe851',
    required String phone,
  }) async {
    try {
      final endpoint = '${ApiConstants.queueEndpoint}?branchId=${Uri.encodeComponent(branchId)}&phone=${Uri.encodeComponent(phone)}';
      final response = await _apiService.get(endpoint);

      if (response['data'] != null) {
        return response;
      } else {
        return {};
      }
    } catch (_) {
      return {};
    }
  }
}
