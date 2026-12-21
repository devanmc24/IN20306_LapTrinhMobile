import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/cat_fact.dart';

class AuthResult {
  final bool success;
  final String message;

  AuthResult({required this.success, required this.message});
}

class ApiService {
  static const String _factUrl = 'https://catfact.ninja/fact';
  static const String _loginUrl = 'https://reqres.in/api/login';
  static const String _registerUrl = 'https://reqres.in/api/register';

  static Future<String?> getRandomFact() async {
    try {
      final response = await http
          .get(Uri.parse(_factUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final catFact = CatFact.fromJson(data);
        return catFact.fact;
      } else {
        throw Exception('Lỗi máy chủ: Mã ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('Không có kết nối Internet. Vui lòng kiểm tra mạng.');
    } on TimeoutException {
      throw Exception('Kết nối quá thời gian chờ. Vui lòng thử lại.');
    } catch (e) {
      throw Exception('Không thể tải dữ liệu: $e');
    }
  }

  static Future<AuthResult> registerAPI(String email, String password) async {
    try {
      final response = await http
          .post(
        Uri.parse(_registerUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.trim(),
          'password': password.trim(),
        }),
      )
          .timeout(const Duration(seconds: 10));

      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return AuthResult(
          success: true,
          message: 'Đăng ký thành công! Token: ${data['token']}',
        );
      } else {
        return AuthResult(
          success: false,
          message: data['error'] ?? 'Đăng ký thất bại (Mã ${response.statusCode})',
        );
      }
    } on SocketException {
      return AuthResult(
        success: false,
        message: 'Không có kết nối Internet.',
      );
    } on TimeoutException {
      return AuthResult(
        success: false,
        message: 'Hết thời gian kết nối tới máy chủ.',
      );
    } catch (e) {
      return AuthResult(success: false, message: 'Lỗi không xác định: $e');
    }
  }

  static Future<AuthResult> loginAPI(String email, String password) async {
    try {
      final response = await http
          .post(
        Uri.parse(_loginUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.trim(),
          'password': password.trim(),
        }),
      )
          .timeout(const Duration(seconds: 10));

      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return AuthResult(
          success: true,
          message: 'Đăng nhập thành công! Token: ${data['token']}',
        );
      } else {
        return AuthResult(
          success: false,
          message: data['error'] ?? 'Đăng nhập thất bại (Mã ${response.statusCode})',
        );
      }
    } on SocketException {
      return AuthResult(
        success: false,
        message: 'Không có kết nối Internet.',
      );
    } on TimeoutException {
      return AuthResult(
        success: false,
        message: 'Hết thời gian kết nối tới máy chủ.',
      );
    } catch (e) {
      return AuthResult(success: false, message: 'Lỗi không xác định: $e');
    }
  }
}