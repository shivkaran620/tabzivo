class UserModel {
  final String id;
  final String firstName;
  final String lastName;
  final String fullName;
  final String phone;
  final String email;
  final String? dateOfBirth;
  final String memberCode;
  final String tier;
  final List<String> allergies;
  final List<String> dietaryPreferences;
  final String? avatarUrl;
  final String createdAt;
  final int pointsBalance;
  final String? token;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.phone,
    required this.email,
    this.dateOfBirth,
    required this.memberCode,
    required this.tier,
    required this.allergies,
    required this.dietaryPreferences,
    this.avatarUrl,
    required this.createdAt,
    required this.pointsBalance,
    this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      dateOfBirth: json['dateOfBirth'] as String?,
      memberCode: json['memberCode'] as String? ?? '',
      tier: json['tier'] as String? ?? '',
      allergies: (json['allergies'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      dietaryPreferences: (json['dietaryPreferences'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      avatarUrl: json['avatarUrl'] as String?,
      createdAt: json['createdAt'] as String? ?? '',
      pointsBalance: (json['pointsBalance'] as num?)?.toInt() ?? 0,
      token: json['token'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'fullName': fullName,
      'phone': phone,
      'email': email,
      'dateOfBirth': dateOfBirth,
      'memberCode': memberCode,
      'tier': tier,
      'allergies': allergies,
      'dietaryPreferences': dietaryPreferences,
      'avatarUrl': avatarUrl,
      'createdAt': createdAt,
      'pointsBalance': pointsBalance,
      'token': token,
    };
  }
}
