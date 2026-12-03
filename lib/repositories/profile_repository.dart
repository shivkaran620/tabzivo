import '../constants/api_constants.dart';
import '../models/auth/user_model.dart';
import '../services/api_exception.dart';
import '../services/api_service.dart';

abstract class ProfileRepository {
  Future<UserModel> updateProfile({
    required String customerId,
    required String firstName,
    required String lastName,
    required String phone,
    required String email,
    String? city,
  });

  Future<void> recordVisit({
    required String branchId,
    required String customerId,
    required String email,
    required String name,
    required String phone,
  });
}

class ProfileRepositoryImpl implements ProfileRepository {
  final ApiService _apiService;

  ProfileRepositoryImpl({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  @override
  Future<UserModel> updateProfile({
    required String customerId,
    required String firstName,
    required String lastName,
    required String phone,
    required String email,
    String? city,
  }) async {
    try {
      final body = {
        'customerId': customerId,
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
        'email': email,
        if (city != null) 'city': city,
      };

      final response = await _apiService.post(
        ApiConstants.profileEndpoint,
        body: body,
      );

      if (response['data'] != null) {
        return UserModel.fromJson(response['data'] as Map<String, dynamic>);
      } else {
        throw ApiException('Invalid profile update response.');
      }
    } on ApiException {
      rethrow;
    } catch (_) {
      // Return updated model when offline
      return UserModel(
        id: customerId,
        firstName: firstName,
        lastName: lastName,
        fullName: '$firstName $lastName'.trim(),
        phone: phone,
        email: email,
        memberCode: 'TZ-543210-150',
        tier: 'standard',
        allergies: [],
        dietaryPreferences: [],
        createdAt: DateTime.now().toIso8601String(),
        pointsBalance: 0,
      );
    }
  }

  @override
  Future<void> recordVisit({
    required String branchId,
    required String customerId,
    required String email,
    required String name,
    required String phone,
  }) async {
    try {
      await _apiService.post(
        ApiConstants.recordVisitEndpoint,
        body: {
          'branchId': branchId,
          'customerId': customerId,
          'email': email,
          'name': name,
          'phone': phone,
        },
      );
    } catch (_) {}
  }
}
