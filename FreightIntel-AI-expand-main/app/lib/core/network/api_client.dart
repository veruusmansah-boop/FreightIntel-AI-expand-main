import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class ApiClient {
  ApiClient._();
  static final instance = ApiClient._();

  static const _candidates = <String>[
    'http://127.0.0.1:4100/api/v1',
    'http://10.0.2.2:4100/api/v1',
  ];

  String? _resolvedBase;
  String? accessToken;
  String? companyId;
  Map<String, dynamic>? currentUser;
  bool lastCallOnline = false;

  String get currentBaseUrl => _resolvedBase ?? _candidates.first;

  void setCustomBaseUrl(String? rawUrl) {
    final trimmed = rawUrl?.trim() ?? '';
    if (trimmed.isEmpty) {
      _resolvedBase = null;
      return;
    }
    var normalized =
        trimmed.endsWith('/') ? trimmed.substring(0, trimmed.length - 1) : trimmed;
    if (!normalized.endsWith('/api/v1')) {
      normalized = '$normalized/api/v1';
    }
    _resolvedBase = normalized;
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _request('GET', path, query: query);

  Future<Uint8List?> download(String path, {Map<String, String>? query}) async {
    final bases = _resolvedBase != null
        ? <String>[_resolvedBase!, ..._candidates.where((c) => c != _resolvedBase)]
        : _candidates;
    final headers = <String, String>{
      if (companyId != null && companyId!.isNotEmpty) 'x-company-id': companyId!,
      if (accessToken != null && accessToken!.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };
    for (final base in bases) {
      try {
        final uri = Uri.parse('$base$path').replace(queryParameters: query);
        final res = await http
            .get(uri, headers: headers)
            .timeout(const Duration(seconds: 20));
        lastCallOnline = true;
        if (res.statusCode == 200 && res.bodyBytes.isNotEmpty) {
          _resolvedBase ??= base;
          return res.bodyBytes;
        }
        return null;
      } catch (_) {
        continue;
      }
    }
    lastCallOnline = false;
    return null;
  }

  Future<dynamic> post(String path, {Map<String, dynamic>? body}) =>
      _request('POST', path, body: body);

  Future<dynamic> patch(String path, {Map<String, dynamic>? body}) =>
      _request('PATCH', path, body: body);

  Future<Map<String, dynamic>?> login(String email, String password) async {
    final res = await post('/auth/login', body: {
      'email': email.trim(),
      'password': password,
    });
    if (res is Map<String, dynamic>) {
      accessToken = res['accessToken'] as String?;
      print('DEBUG LOGIN: accessToken = $accessToken'); // Debug
      final user = res['user'];
      if (user is Map<String, dynamic>) {
        currentUser = user;
        final company = user['company'];
        companyId = company is Map<String, dynamic>
            ? company['id'] as String?
            : user['companyId'] as String?;
      }
      return res;
    }
    return null;
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    final bases = _resolvedBase != null
        ? <String>[
            _resolvedBase!,
            ..._candidates.where((c) => c != _resolvedBase),
          ]
        : _candidates;

    final headers = <String, String>{
      'Accept': 'application/json',
      if (companyId != null && companyId!.isNotEmpty)
        'x-company-id': companyId!,
      if (accessToken != null && accessToken!.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
      if (body != null) 'Content-Type': 'application/json; charset=utf-8',
    };
    final encodedBody = body != null ? jsonEncode(body) : null;

    for (final base in bases) {
      try {
        var uri = Uri.parse('$base$path');
        if (query != null && query.isNotEmpty) {
          uri = uri.replace(queryParameters: query);
        }
        // PERBAIKAN: Gunakan Duration(seconds: 10) bukan milliseconds: 10
        const timeout = Duration(seconds: 10);
        final http.Response res = switch (method) {
          'POST' => await http
              .post(uri, headers: headers, body: encodedBody)
              .timeout(timeout),
          'PATCH' => await http
              .patch(uri, headers: headers, body: encodedBody)
              .timeout(timeout),
          _ => await http.get(uri, headers: headers).timeout(timeout),
        };
        if (res.statusCode >= 200 && res.statusCode < 300) {
          _resolvedBase = base;
          lastCallOnline = true;
          final text = utf8.decode(res.bodyBytes);
          return text.isEmpty ? null : jsonDecode(text);
        } else {
          print('DEBUG REQUEST: ${res.statusCode} untuk $path'); // Debug
          if (res.statusCode == 401) {
            print('DEBUG: Token tidak valid atau kedaluwarsa.');
          }
        }
      } catch (e) {
        print('DEBUG REQUEST ERROR: $e untuk $path'); // Debug
      }
    }
    lastCallOnline = false;
    return null;
  }
}