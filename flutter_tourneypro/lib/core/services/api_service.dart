import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_tourneypro/core/config/environment.dart';
import 'package:flutter_tourneypro/core/services/storage_service.dart';
import 'package:flutter_tourneypro/core/utils/navigation_service.dart';
import 'package:flutter_tourneypro/features/auth/ui/login_page.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException({required this.statusCode, required this.message});

  @override
  String toString() => message;
}

class ApiService {
  final String _baseUrl = Environment.apiBaseUrl;
  final Duration _timeout =
      Duration(seconds: Environment.requestTimeoutSeconds);

  Future<Map<String, String>> _getHeaders(
      {bool requiresAuth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (requiresAuth) {
      final token = await StorageService.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  void _handleError(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;

    String message;

    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 422 && body.containsKey('errors')) {
        final errors = body['errors'] as Map<String, dynamic>;
        final firstError = errors.values.first;
        message = (firstError is List ? firstError.first : firstError)
            .toString();
      } else {
        message = body['message'] as String? ??
            'Error del servidor (${response.statusCode})';
      }
    } catch (_) {
      message = 'Error del servidor (${response.statusCode})';
    }

    if (response.statusCode == 401) {
      message = 'Sesión expirada. Por favor inicia sesión de nuevo.';
      
      StorageService.clearAll();
      navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (_) => false,
      );
    }

    throw ApiException(statusCode: response.statusCode, message: message);
  }

  Future<dynamic> get(String endpoint, {bool requiresAuth = true}) async {
    final headers = await _getHeaders(requiresAuth: requiresAuth);
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/$endpoint'), headers: headers)
          .timeout(_timeout);
      _handleError(response);
      return jsonDecode(response.body);
    } on SocketException {
      throw ApiException(statusCode: 0, message: 'Sin conexión a internet');
    } on TimeoutException {
      throw ApiException(
          statusCode: 408, message: 'Tiempo de espera agotado');
    }
  }

  Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> body, {
    bool requiresAuth = true,
  }) async {
    final headers = await _getHeaders(requiresAuth: requiresAuth);
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/$endpoint'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(_timeout);
      _handleError(response);
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    } on SocketException {
      throw ApiException(statusCode: 0, message: 'Sin conexión a internet');
    } on TimeoutException {
      throw ApiException(
          statusCode: 408, message: 'Tiempo de espera agotado');
    }
  }

  Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    final headers = await _getHeaders();
    try {
      final response = await http
          .put(
            Uri.parse('$_baseUrl/$endpoint'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(_timeout);
      _handleError(response);
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    } on SocketException {
      throw ApiException(statusCode: 0, message: 'Sin conexión a internet');
    } on TimeoutException {
      throw ApiException(
          statusCode: 408, message: 'Tiempo de espera agotado');
    }
  }

  Future<dynamic> delete(String endpoint) async {
    final headers = await _getHeaders();
    try {
      final response = await http
          .delete(
            Uri.parse('$_baseUrl/$endpoint'),
            headers: headers,
          )
          .timeout(_timeout);
      _handleError(response);
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    } on SocketException {
      throw ApiException(statusCode: 0, message: 'Sin conexión a internet');
    } on TimeoutException {
      throw ApiException(
          statusCode: 408, message: 'Tiempo de espera agotado');
    }
  }
}
