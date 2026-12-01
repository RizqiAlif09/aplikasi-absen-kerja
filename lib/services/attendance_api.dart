import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AttendanceApi {
  AttendanceApi({
    String? baseUrl,
    http.Client? client,
    FlutterSecureStorage? storage,
  })  : baseUrl = (baseUrl ??
                const String.fromEnvironment(
                  'API_BASE_URL',
                  defaultValue: 'http://10.0.2.2:3001/api',
                ))
            .replaceFirst(RegExp(r'/$'), ''),
        _client = client ?? http.Client(),
        _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'attendance_access_token';

  final String baseUrl;
  final http.Client _client;
  final FlutterSecureStorage _storage;

  Future<Map<String, dynamic>> login({
    required String employeeCode,
    required String pin,
  }) async {
    final response = await _send(
      'POST',
      '/auth/login',
      body: {'employeeCode': employeeCode, 'pin': pin},
      authenticated: false,
    );
    final token = response['accessToken'];
    if (token is! String || token.isEmpty) {
      throw const AttendanceApiException('Server tidak mengirim token login.');
    }
    await _storage.write(key: _tokenKey, value: token);
    final user = response['user'];
    if (user is! Map<String, dynamic>) {
      await clearToken();
      throw const AttendanceApiException('Data akun dari server tidak valid.');
    }
    return user;
  }

  Future<Map<String, dynamic>> currentUser() => _send('GET', '/auth/me');

  Future<Map<String, dynamic>> changePin({
    required String currentPin,
    required String newPin,
  }) =>
      _send(
        'POST',
        '/auth/change-pin',
        body: {'currentPin': currentPin, 'newPin': newPin},
      );

  Future<bool> hasToken() async {
    final token = await _storage.read(key: _tokenKey);
    return token != null && token.isNotEmpty;
  }

  Future<void> clearToken() => _storage.delete(key: _tokenKey);

  Future<Map<String, dynamic>> today() => _send('GET', '/attendance/today');

  Future<Map<String, dynamic>> history(String month) => _send(
      'GET', '/attendance/history?month=${Uri.encodeQueryComponent(month)}');

  Future<Map<String, dynamic>> overtime(String month) => _send(
        'GET',
        '/attendance/overtime?month=${Uri.encodeQueryComponent(month)}',
      );

  Future<Map<String, dynamic>> corrections() =>
      _send('GET', '/attendance/corrections');

  Future<Map<String, dynamic>> submitAttendance({
    required String type,
    required double latitude,
    required double longitude,
    required double accuracyM,
    required bool isMocked,
    required String idempotencyKey,
    required bool livenessPassed,
  }) =>
      _send(
        'POST',
        '/attendance/events',
        body: {
          'type': type,
          'latitude': latitude,
          'longitude': longitude,
          'accuracyM': accuracyM,
          'isMocked': isMocked,
          'idempotencyKey': idempotencyKey,
          'livenessPassed': livenessPassed,
        },
      );

  Future<Map<String, dynamic>> submitCorrection({
    required String attendanceId,
    required String reason,
  }) =>
      _send(
        'POST',
        '/attendance/corrections',
        body: {'attendanceId': attendanceId, 'reason': reason},
      );

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, Object?>? body,
    bool authenticated = true,
  }) async {
    final request = http.Request(method, Uri.parse('$baseUrl$path'))
      ..headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    if (authenticated) {
      final token = await _storage.read(key: _tokenKey);
      if (token == null || token.isEmpty) {
        throw const AttendanceApiException(
            'Sesi berakhir. Silakan masuk lagi.');
      }
      request.headers['Authorization'] = 'Bearer $token';
    }

    late final http.Response response;
    try {
      final streamedResponse =
          await _client.send(request).timeout(const Duration(seconds: 20));
      response = await http.Response.fromStream(streamedResponse)
          .timeout(const Duration(seconds: 20));
    } on Exception catch (error) {
      throw AttendanceApiException('Tidak dapat terhubung ke server: $error');
    }

    Object? payload;
    try {
      payload = jsonDecode(response.body);
    } on FormatException {
      throw AttendanceApiException(
        'Server mengirim respons yang tidak dapat dibaca (${response.statusCode}).',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = payload is Map<String, dynamic>
          ? payload['message']?.toString() ?? 'Permintaan gagal.'
          : 'Permintaan gagal.';
      throw AttendanceApiException(message, statusCode: response.statusCode);
    }
    if (payload is! Map<String, dynamic>) {
      throw const AttendanceApiException('Format respons server tidak valid.');
    }
    return payload;
  }

  void close() => _client.close();
}

class AttendanceApiException implements Exception {
  const AttendanceApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}
