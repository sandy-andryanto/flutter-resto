/// Shared HTTP client for the Express/PostgreSQL backend.
///
/// Every page used to repeat the same base-url / token / jsonDecode code and
/// treated *any* failure as "log the user out". This keeps that in one place:
///   * adds the Bearer token,
///   * decodes JSON safely,
///   * turns error bodies (`{error: "..."}`, `{error: {field: ["..."]}}`,
///     `{message: "..."}`) into one readable string,
///   * clears the session on HTTP 401 only.
import 'dart:async';
import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String message;

  const ApiException(this.message, [this.statusCode]);

  bool get unauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Reads numbers from the API regardless of shape: `12.5`, `"12.50"`
/// (Postgres DECIMAL as string) or the legacy Mongo `{"$numberDecimal": "12.5"}`.
double toDouble(dynamic value, [double fallback = 0]) {
  if (value == null) return fallback;
  if (value is num) return value.toDouble();
  if (value is Map && value.containsKey(r'$numberDecimal')) {
    return toDouble(value[r'$numberDecimal'], fallback);
  }
  return double.tryParse(value.toString()) ?? fallback;
}

int toInt(dynamic value, [int fallback = 0]) {
  if (value == null) return fallback;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? double.tryParse(value.toString())?.toInt() ?? fallback;
}

String money(dynamic value) => toDouble(value).toStringAsFixed(2);

/// `[{...}, {...}]` (as decoded JSON) -> `List<Map<String, dynamic>>`.
List<Map<String, dynamic>> toMapList(dynamic value) {
  if (value is! List) return [];
  return value
      .whereType<Map>()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();
}

String _flatten(dynamic error) {
  if (error == null) return '';
  if (error is String) return error;
  if (error is List) return error.map(_flatten).where((s) => s.isNotEmpty).join('\n');
  if (error is Map) {
    return error.entries.map((e) {
      final text = _flatten(e.value);
      return text.isEmpty ? '' : '${e.key} $text';
    }).where((s) => s.isNotEmpty).join('\n');
  }
  return error.toString();
}

String errorMessageFrom(dynamic body, [String fallback = 'Something went wrong. Please try again.']) {
  if (body is Map) {
    final text = _flatten(body['error'] ?? body['message']);
    if (text.isNotEmpty) return text;
  }
  return fallback;
}

class Api {
  static const Duration _timeout = Duration(seconds: 20);

  static String get baseUrl {
    final url = (dotenv.env['APP_BACKEND_URL'] ?? '').trim();
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  static Future<String?> token() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  static Future<dynamic> get(
    String path, {
    Map<String, String>? query,
    bool auth = true,
  }) {
    return _send('GET', path, query: query, auth: auth);
  }

  static Future<dynamic> post(
    String path,
    Map<String, dynamic> body, {
    bool auth = true,
  }) {
    return _send('POST', path, body: body, auth: auth);
  }

  static Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (auth) {
      final t = await token();
      if (t != null) headers['Authorization'] = 'Bearer $t';
    }

    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    http.Response response;
    try {
      response = method == 'GET'
          ? await http.get(uri, headers: headers).timeout(_timeout)
          : await http
              .post(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(_timeout);
    } on TimeoutException {
      throw const ApiException('The server took too long to respond.');
    } catch (_) {
      throw const ApiException(
        'Unable to reach the server. Check your connection and APP_BACKEND_URL.',
      );
    }

    dynamic decoded;
    try {
      decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    } catch (_) {
      decoded = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    if (response.statusCode == 401 && auth) {
      await clearSession();
      throw const ApiException('Your session has expired. Please sign in again.', 401);
    }

    throw ApiException(errorMessageFrom(decoded), response.statusCode);
  }
}
