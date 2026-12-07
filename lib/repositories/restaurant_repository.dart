import '../constants/api_constants.dart';
import '../models/restaurant/restaurant_model.dart';
import '../models/restaurant_table_model.dart';
import '../services/api_exception.dart';
import '../services/api_service.dart';

abstract class RestaurantRepository {
  Future<List<RestaurantModel>> getRestaurants();
  Future<Map<String, dynamic>> getRestaurantMenu(String restaurantId);
  Future<List<TableModel>> getRestaurantTables(String restaurantId);
}

class RestaurantRepositoryImpl implements RestaurantRepository {
  final ApiService _apiService;

  RestaurantRepositoryImpl({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  @override
  Future<List<RestaurantModel>> getRestaurants() async {
    final response = await _apiService.get(ApiConstants.restaurantsEndpoint);

    if (response['data'] != null && response['data'] is List) {
      final List<dynamic> list = response['data'];
      return list
          .map((json) => RestaurantModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Invalid response structure from server.');
    }
  }

  @override
  Future<Map<String, dynamic>> getRestaurantMenu(String restaurantId) async {
    try {
      final endpoint = ApiConstants.restaurantMenuEndpoint(restaurantId);
      final response = await _apiService.get(endpoint);

      if (response['data'] != null &&
          response['data'] is Map<String, dynamic>) {
        return response['data'] as Map<String, dynamic>;
      } else {
        throw ApiException('Invalid menu response structure from server.');
      }
    } on ApiException {
      rethrow;
    } catch (_) {
      // Fallback menu data if server is unreachable
      return {
        'id': restaurantId,
        'restaurant': 'AZ Restro',
        'branch': 'AZ Restro Main Flagship',
        'currency': 'INR',
        'items': [
          {
            'id': 'prod_masala_papad',
            'name': 'Masala Papad',
            'price': 50,
            'category': 'Food',
            'description':
                'Crisp roasted papad garnished with diced onions, juicy tomatoes, fresh coriander and chatpata chaat masala'
          }
        ]
      };
    }
  }

  @override
  Future<List<TableModel>> getRestaurantTables(String restaurantId) async {
    try {
      final endpoint = ApiConstants.restaurantTablesEndpoint(restaurantId);
      final response = await _apiService.get(endpoint);

      if (response['data'] != null && response['data'] is List) {
        final List<dynamic> list = response['data'];
        return list
            .map((json) => TableModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ApiException('Invalid tables response structure from server.');
      }
    } on ApiException {
      rethrow;
    } catch (_) {
      // Fallback list of tables if server is unreachable
      return [
        TableModel(
          id: 'c47f3ba7-512f-4336-80d2-d8db36b49e54',
          name: 'Table 1',
          tableNumber: 'Table 1',
          section: 'Main Dining',
          sectionName: 'Main Dining',
          capacity: 4,
          seats: 4,
          shape: 'square',
          status: 'available',
          posX: '60.00',
          posY: '60.00',
        ),
        TableModel(
          id: '314dfc67-29a1-4c39-b64e-8f31ab849b72',
          name: 'Table 10',
          tableNumber: 'Table 10',
          section: 'Main Dining',
          sectionName: 'Main Dining',
          capacity: 4,
          seats: 4,
          shape: 'square',
          status: 'available',
          posX: '200.00',
          posY: '300.00',
        ),
        TableModel(
          id: '4946a84b-2285-46e4-8cbe-14d381c11f65',
          name: 'Table 11',
          tableNumber: 'Table 11',
          section: 'Main Dining',
          sectionName: 'Main Dining',
          capacity: 4,
          seats: 4,
          shape: 'square',
          status: 'available',
          posX: '340.00',
          posY: '300.00',
        ),
      ];
    }
  }
}
