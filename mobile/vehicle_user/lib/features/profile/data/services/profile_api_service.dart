import 'package:dio/dio.dart';

import '../models/user_profile_model.dart';

class ProfileApiService {
  ProfileApiService(this._dio);

  final Dio _dio;

  Future<UserProfileModel?> getMyProfile() async {
    try {
      final response = await _dio.get('/api/users/me');
      return UserProfileModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<UserProfileModel> saveProfile({
    required String fullName,
    required String email,
    String? phone,
    String role = 'VEHICLE_OWNER',
  }) async {
    final response = await _dio.put(
      '/api/users/me',
      data: {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'role': role,
      },
    );

    return UserProfileModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<void> completeOnboarding() async {
    await _dio.put(
      '/api/users/me/onboarding',
      data: {
        'role': 'VEHICLE_OWNER',
        'onboardingCompleted': true,
        'onboardingStep': 2,
      },
    );
  }
}
