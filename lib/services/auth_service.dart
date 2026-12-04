import 'dart:io';

import 'package:dio/dio.dart';

class AuthService {
  final Dio _dio = Dio(
    BaseOptions(
      //حزمة اعدادات اساسية
      baseUrl: "https://example.com",
      headers: {'Accept': 'application/json'},
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<String?> login(String phone, String password) async {
    try {
      final response = await _dio.post(
        '/login',
        data: {'phone_number': phone, 'password': password},
      );

      if (response.statusCode == 200) {
        return response.data['role'];
      }
      return null;
    } on DioException catch (e) {
      print("Login Error: ${e.response?.data ?? e.message}");
      return null;
    }
  }

  Future<String?> register({
    required String name,
    required String phone,
    required String dob,
    required String password,
    File? avatar,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        'name': name,
        'phone': phone,
        'date_of_birth': dob,
        'password': password,
        if (avatar != null)
          'avatar': await MultipartFile.fromFile(
            avatar.path,
            filename: avatar.path.split('/').last,
          ),
      });

      final response = await _dio.post('/register', data: formData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return null; // نجح بدون أخطاء
      }
      return "Failed to create account";
    } on DioException catch (e) {
      // هون بنسحب رسالة الخطأ اللي بعتها الباك إند (مثلاً: كلمة المرور قصيرة)
      final serverMessage = e.response?.data?['message'];
      if (serverMessage != null) {
        return serverMessage.toString();
      }
      return "Connection error, please try again"; // في حال النت مقطوع
    }
  }
}
