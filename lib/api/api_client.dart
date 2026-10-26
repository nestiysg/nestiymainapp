import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../app/config.dart';

/// An error answer from the nestiy.com API (or no answer at all).
class ApiException implements Exception {
  ApiException(this.message, {this.status = 0, this.code = '', this.data, this.offline = false});

  final String message;
  final int status;

  /// Machine-readable reason, e.g. `confirm_link` or `needs_country`.
  final String code;
  final Map<String, dynamic>? data;
  final bool offline;

  bool get isUnauthorized => status == 401;
  bool get isNotFound => status == 404;

  /// The free plan's limit was reached (`limit` says which); Nestiy Pro has none.
  bool get isPlanLimit => code == 'plan_limit';

  @override
  String toString() => message;
}

/// Thin client for the PHP API in the website's `/api` folder (same as the
/// Smart Office app's). The account is identified by a sign-in token
/// (`X-Nestiy-Token`) instead of the website's cookie.
class ApiClient {
  ApiClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;

  /// Set by [AuthService] once signed in.
  String? token;

  /// Called when the server no longer accepts [token] (signed out elsewhere,
  /// password changed, account removed).
  void Function()? onUnauthorized;

  Map<String, String> get _headers => {
    'Accept': 'application/json',
    // The API's CSRF guard: every POST must carry this header.
    'X-Requested-With': 'NestiyApp',
    'X-Nestiy-Client': 'nestiy-app',
    'X-Nestiy-Device': AppConfig.deviceLabel,
    if (token != null) 'X-Nestiy-Token': token!,
  };

  /// Headers for loading a photo (only its owner may see it).
  Map<String, String> get photoHeaders => {if (token != null) 'X-Nestiy-Token': token!};

  Uri _uri(String endpoint, String action, Map<String, String>? query) {
    return Uri.parse('${AppConfig.apiBase}/$endpoint.php').replace(queryParameters: {'action': action, ...?query});
  }

  Future<Map<String, dynamic>> get(String endpoint, String action, {Map<String, String>? query, Duration timeout = const Duration(seconds: 30)}) {
    return _send(() => _http.get(_uri(endpoint, action, query), headers: _headers), timeout: timeout);
  }

  Future<Map<String, dynamic>> post(String endpoint, String action, [Map<String, dynamic>? body, Duration timeout = const Duration(seconds: 30)]) {
    return _send(
      () => _http.post(_uri(endpoint, action, null), headers: {..._headers, 'Content-Type': 'application/json'}, body: jsonEncode(body ?? const {})),
      timeout: timeout,
    );
  }

  /// Uploads a file as multipart form data (photos).
  Future<Map<String, dynamic>> upload(String endpoint, String action, {required String field, required File file, Map<String, String> fields = const {}}) {
    return _send(() async {
      final req = http.MultipartRequest('POST', _uri(endpoint, action, null))
        ..headers.addAll(_headers)
        ..fields.addAll(fields)
        ..files.add(await http.MultipartFile.fromPath(field, file.path));
      return http.Response.fromStream(await _http.send(req));
    }, timeout: const Duration(seconds: 90));
  }

  Future<Map<String, dynamic>> _send(Future<http.Response> Function() request, {Duration timeout = const Duration(seconds: 30)}) async {
    http.Response res;
    try {
      res = await request().timeout(timeout);
    } catch (_) {
      throw ApiException('Cannot reach Nestiy. Please check your internet connection.', offline: true);
    }
    Map<String, dynamic>? data;
    try {
      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is Map<String, dynamic>) data = decoded;
    } catch (_) {
      data = null;
    }
    if (data == null) {
      throw ApiException(
        'Nestiy is not available right now${res.statusCode != 200 ? ' (error ${res.statusCode})' : ''}. Please try again later.',
        status: res.statusCode,
        offline: true,
      );
    }
    if (res.statusCode >= 400 || data['ok'] == false) {
      final outdated = res.statusCode == 404 && data['error'] == 'Unknown action.';
      final e = ApiException(
        outdated
            ? 'This needs the latest update of the Nestiy website. Please try again later.'
            : (data['error'] as String?) ?? 'Request failed (${res.statusCode}).',
        status: res.statusCode,
        code: (data['code'] as String?) ?? '',
        data: data,
      );
      if (e.isUnauthorized && token != null) onUnauthorized?.call();
      throw e;
    }
    return data;
  }
}
