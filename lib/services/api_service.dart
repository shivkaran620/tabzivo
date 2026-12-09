import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import 'api_exception.dart';
import 'session_manager.dart';

class ApiService {
  final http.Client _client;
  final String _baseUrl;

  ApiService({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConstants.baseUrl;

  Future<Map<String, String>> _buildHeaders(Map<String, String>? customHeaders,
      {bool requireAuth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if (requireAuth) {
      final token = await SessionManager().getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      } else {
        headers['Authorization'] = 'Bearer ';
      }
    }
    if (customHeaders != null) {
      headers.addAll(customHeaders);
    }
    return headers;
  }

  void _logRequest(String method, Uri uri, Map<String, String> headers,
      [dynamic body]) {
    debugPrint('\n==================== 🌐 API REQUEST ====================');
    debugPrint('--> $method $uri');
    debugPrint('Headers: $headers');
    if (body != null) {
      debugPrint('Body: ${jsonEncode(body)}');
    }
    debugPrint('--------------------------------------------------------');
  }

  void _logResponse(String method, Uri uri, http.Response response) {
    debugPrint('\n==================== 📥 API RESPONSE ===================');
    debugPrint('<-- [${response.statusCode}] $method $uri');
    debugPrint('Response Body: ${response.body}');
    debugPrint('========================================================\n');
  }

  void _logError(String method, Uri uri, dynamic error) {
    debugPrint('\n==================== ❌ API ERROR ======================');
    debugPrint('<-- $method $uri');
    debugPrint('Error Details: $error');
    debugPrint('========================================================\n');
  }

  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? headers,
    bool requireAuth = true,
  }) async {
    final uri = Uri.parse('$_baseUrl$endpoint');
    final combinedHeaders =
        await _buildHeaders(headers, requireAuth: requireAuth);

    _logRequest('GET', uri, combinedHeaders);

    try {
      final response = await _client.get(
        uri,
        headers: combinedHeaders,
      );

      _logResponse('GET', uri, response);
      return _handleResponse(response);
    } catch (e) {
      _logError('GET', uri, e);
      if (e is ApiException) rethrow;
      throw ApiException('Network error: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> post(
    String endpoint, {
    required Map<String, dynamic> body,
    Map<String, String>? headers,
    bool requireAuth = true,
  }) async {
    final uri = Uri.parse('$_baseUrl$endpoint');
    final combinedHeaders =
        await _buildHeaders(headers, requireAuth: requireAuth);

    _logRequest('POST', uri, combinedHeaders, body);

    try {
      final response = await _client.post(
        uri,
        headers: combinedHeaders,
        body: jsonEncode(body),
      );

      _logResponse('POST', uri, response);
      return _handleResponse(response);
    } catch (e) {
      _logError('POST', uri, e);
      if (e is ApiException) rethrow;
      throw ApiException('Network error: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> put(
    String endpoint, {
    required Map<String, dynamic> body,
    Map<String, String>? headers,
    bool requireAuth = true,
  }) async {
    final uri = Uri.parse('$_baseUrl$endpoint');
    final combinedHeaders =
        await _buildHeaders(headers, requireAuth: requireAuth);

    _logRequest('PUT', uri, combinedHeaders, body);

    try {
      final response = await _client.put(
        uri,
        headers: combinedHeaders,
        body: jsonEncode(body),
      );

      _logResponse('PUT', uri, response);
      return _handleResponse(response);
    } catch (e) {
      _logError('PUT', uri, e);
      if (e is ApiException) rethrow;
      throw ApiException('Network error: ${e.toString()}');
    }
  }

  // ===========================================================================
  // LIVE QUEUE APIs (Without Client Login)
  // ===========================================================================

  /// Get Live Queue Status (Guest by Phone or Logged-in Diner)
  /// Returns waitingCount, estimatedWaitMinutes, and up to 5 active tickets
  Future<Map<String, dynamic>> getLiveQueueStatus({
    required String branchId,
    String? phone,
  }) async {
    final endpoint = phone != null && phone.isNotEmpty
        ? '${ApiConstants.queueEndpoint}?branchId=$branchId&phone=$phone'
        : '${ApiConstants.queueEndpoint}?branchId=$branchId';
    return await get(endpoint);
  }

  /// Join Live Queue (Create Ticket for Guest)
  /// Adds a guest to the waitlist queue and returns ticket_number + estimated_wait_minutes
  Future<Map<String, dynamic>> joinLiveQueue({
    required String branchId,
    required int partySize,
    required String customerName,
    required String phone,
    String? preferredSectionId,
    String? notes,
  }) async {
    final endpoint = ApiConstants.queueEndpoint;
    final body = {
      'branchId': branchId,
      'partySize': partySize,
      'customerName': customerName,
      'phone': phone,
      'preferredSectionId': preferredSectionId,
      'notes': notes,
    };
    return await post(endpoint, body: body);
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(
          'Invalid response format from server (${response.statusCode}).');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (body['success'] == true || body.containsKey('data')) {
        return body;
      } else {
        final msg =
            _extractErrorMessage(body) ?? 'An unexpected error occurred.';
        throw ApiException(msg, statusCode: response.statusCode);
      }
    } else {
      final msg =
          _extractErrorMessage(body) ?? 'Server error (${response.statusCode})';
      throw ApiException(msg, statusCode: response.statusCode);
    }
  }

  String? _extractErrorMessage(Map<String, dynamic> body) {
    if (body['error'] != null) {
      final error = body['error'];
      if (error is Map && error['message'] != null) {
        return error['message'].toString();
      }
      if (error is List) {
        return error.join('\n');
      }
      if (error is String) {
        return error;
      }
    }

    if (body['message'] != null) {
      final message = body['message'];
      if (message is Map && message['message'] != null) {
        return message['message'].toString();
      }
      if (message is List) {
        return message.join('\n');
      }
      if (message is String) {
        return message;
      }
    }

    return null;
  }
}
