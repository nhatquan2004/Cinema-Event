import 'dart:io';
import 'package:cinemaapp/models/user_model.dart';
import 'package:cinemaapp/services/api_client.dart';
import 'package:dio/dio.dart';

class UserService {
  final ApiClient _apiClient;

  UserService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<User> getUserProfile() async {
    try {
      final response = await _apiClient.get('/auth/users/me');
      return User.fromJson(response.data);
    } on DioException catch (e) {
      throw _apiClient.handleError(e);
    }
  }

  Future<User> updateUserProfile({
    String? displayName,
    String? dateOfBirth,
    String? nationality,
    String? citizenId,
    String? phoneNumber,
    File? profileImage,
  }) async {
    try {
      final Map<String, dynamic> data = {
        'full_name': displayName,
        'date_of_birth': dateOfBirth,
        'nationality': nationality,
        'citizen_id': citizenId,
        'phone_number': phoneNumber,
      };

      // Remove null or empty values so we only send updated fields
      data.removeWhere((key, value) => value == null || value.isEmpty);

      if (profileImage != null) {
        String fileName = profileImage.path.split('/').last;
        data['profile_image'] = await MultipartFile.fromFile(
          profileImage.path,
          filename: fileName,
        );
      }

      final formData = FormData.fromMap(data);

      final response = await _apiClient.put(
        '/auth/users/me',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      return User.fromJson(response.data);
    } on DioException catch (e) {
      throw _apiClient.handleError(e);
    }
  }
}
