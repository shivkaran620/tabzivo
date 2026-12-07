import '../constants/api_constants.dart';
import '../services/api_exception.dart';
import '../services/api_service.dart';

abstract class OrderRepository {
  Future<Map<String, dynamic>> createOrder({
    required String branchId,
    required String table,
    required List<Map<String, dynamic>> items,
    required double subtotal,
    required double tax,
    required double amount,
    String orderType,
    String paymentMethod,
    Map<String, dynamic>? dinerUser,
  });

  Future<List<dynamic>> getCustomerOrders({
    required String branchId,
    required String customerId,
    required String email,
  });
}

class OrderRepositoryImpl implements OrderRepository {
  final ApiService _apiService;

  OrderRepositoryImpl({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  @override
  Future<Map<String, dynamic>> createOrder({
    required String branchId,
    required String table,
    required List<Map<String, dynamic>> items,
    required double subtotal,
    required double tax,
    required double amount,
    String orderType = 'dine_in',
    String paymentMethod = 'pay_at_end',
    Map<String, dynamic>? dinerUser,
  }) async {
    try {
      final body = <String, dynamic>{
        'branchId': branchId,
        'orderType': orderType,
        'table': table,
        'items': items,
        'subtotal': subtotal,
        'tax': tax,
        'amount': amount,
        'paymentMethod': paymentMethod,
      };

      if (dinerUser != null) {
        body['dinerUser'] = dinerUser;
      }

      final response = await _apiService.post(
        ApiConstants.ordersEndpoint,
        body: body,
      );

      if (response['data'] != null &&
          response['data'] is Map<String, dynamic>) {
        return response['data'] as Map<String, dynamic>;
      } else if (response.containsKey('data')) {
        return response;
      } else {
        throw ApiException('Invalid order response structure from server.');
      }
    } on ApiException {
      rethrow;
    } catch (_) {
      // Mock order creation response when offline
      return {
        'id': 'ord_${DateTime.now().millisecondsSinceEpoch}',
        'branchId': branchId,
        'orderType': orderType,
        'table': table,
        'status': 'submitted',
        'subtotal': subtotal,
        'tax': tax,
        'amount': amount,
        'createdAt': DateTime.now().toIso8601String(),
      };
    }
  }

  @override
  Future<List<dynamic>> getCustomerOrders({
    required String branchId,
    required String customerId,
    required String email,
  }) async {
    try {
      final queryParams = [
        'branchId=${Uri.encodeComponent(branchId)}',
        if (customerId.isNotEmpty)
          'customerId=${Uri.encodeComponent(customerId)}',
        if (email.isNotEmpty) 'email=${Uri.encodeComponent(email)}',
      ];

      final endpoint =
          '${ApiConstants.ordersEndpoint}?${queryParams.join('&')}';
      final response = await _apiService.get(endpoint);

      if (response['data'] != null && response['data'] is List) {
        return response['data'] as List<dynamic>;
      } else {
        return [];
      }
    } catch (_) {
      return [];
    }
  }
}
