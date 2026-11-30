import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/config.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/models/project.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => statusCode == null ? message : '[$statusCode] $message';
}

class ApiClient {
  ApiClient({String? baseUrl, http.Client? client})
    : baseUrl = (baseUrl ?? apiBaseUrl).replaceAll(RegExp(r'/+$'), ''),
      _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> _headers({String? token, bool jsonBody = false}) {
    return <String, String>{
      'Accept': 'application/json',
      if (jsonBody) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Token $token',
    };
  }

  Future<List<Project>> getProjects({String? token}) async {
    final http.Response response = await _client.get(
      _uri('/api/v1/projects/'),
      headers: _headers(token: token),
    );
    if (response.statusCode != 200) {
      throw ApiException(
        'Gagal memuat daftar proyek: ${response.body}',
        statusCode: response.statusCode,
      );
    }
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((dynamic item) => Project.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Project> createProject(
    Project project, {
    required String token,
  }) async {
    final http.Response response = await _client.post(
      _uri('/api/v1/projects/'),
      headers: _headers(token: token, jsonBody: true),
      body: jsonEncode(project.toJson()),
    );
    if (response.statusCode != 201) {
      throw ApiException(
        'Gagal menyimpan proyek: ${response.body}',
        statusCode: response.statusCode,
      );
    }
    return Project.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<Project> updateProject(
    String id,
    Project project, {
    required String token,
  }) async {
    final http.Response response = await _client.patch(
      _uri('/api/v1/projects/$id/'),
      headers: _headers(token: token, jsonBody: true),
      body: jsonEncode(project.toJson()),
    );
    if (response.statusCode != 200) {
      throw ApiException(
        'Gagal memperbarui proyek: ${response.body}',
        statusCode: response.statusCode,
      );
    }
    return Project.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> deleteProject(String id, {required String token}) async {
    final http.Response response = await _client.delete(
      _uri('/api/v1/projects/$id/'),
      headers: _headers(token: token),
    );
    if (response.statusCode != 204) {
      throw ApiException(
        'Gagal menghapus proyek: ${response.body}',
        statusCode: response.statusCode,
      );
    }
  }

  Future<List<Experience>> getExperiences({String? token}) async {
    final http.Response response = await _client.get(
      _uri('/api/v1/experiences/'),
      headers: _headers(token: token),
    );
    if (response.statusCode != 200) {
      throw ApiException(
        'Gagal memuat daftar experience: ${response.body}',
        statusCode: response.statusCode,
      );
    }
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map(
          (dynamic item) => Experience.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<Experience> createExperience(
    Experience experience, {
    required String token,
  }) async {
    final http.Response response = await _client.post(
      _uri('/api/v1/experiences/'),
      headers: _headers(token: token, jsonBody: true),
      body: jsonEncode(experience.toJson()),
    );
    if (response.statusCode != 201) {
      throw ApiException(
        'Gagal menyimpan experience: ${response.body}',
        statusCode: response.statusCode,
      );
    }
    return Experience.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<Experience> updateExperience(
    String id,
    Experience experience, {
    required String token,
  }) async {
    final http.Response response = await _client.patch(
      _uri('/api/v1/experiences/$id/'),
      headers: _headers(token: token, jsonBody: true),
      body: jsonEncode(experience.toJson()),
    );
    if (response.statusCode != 200) {
      throw ApiException(
        'Gagal memperbarui experience: ${response.body}',
        statusCode: response.statusCode,
      );
    }
    return Experience.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> deleteExperience(String id, {required String token}) async {
    final http.Response response = await _client.delete(
      _uri('/api/v1/experiences/$id/'),
      headers: _headers(token: token),
    );
    if (response.statusCode != 204) {
      throw ApiException(
        'Gagal menghapus experience: ${response.body}',
        statusCode: response.statusCode,
      );
    }
  }

  Future<String> login(String username, String password) async {
    final http.Response response = await _client.post(
      _uri('/api/v1/auth/token/'),
      headers: _headers(jsonBody: true),
      body: jsonEncode(<String, String>{
        'username': username,
        'password': password,
      }),
    );
    if (response.statusCode != 200) {
      throw ApiException(
        'Login gagal. Periksa kembali username dan password.',
        statusCode: response.statusCode,
      );
    }
    final Map<String, dynamic> decoded =
        jsonDecode(response.body) as Map<String, dynamic>;
    final String? token = decoded['token'] as String?;
    if (token == null || token.isEmpty) {
      throw const ApiException('Token tidak ditemukan pada respons server.');
    }
    return token;
  }

  Future<void> logout(String token) async {
    final http.Response response = await _client.post(
      _uri('/api/v1/auth/logout/'),
      headers: _headers(token: token),
    );
    if (response.statusCode != 204 &&
        response.statusCode != 200 &&
        response.statusCode != 401) {
      throw ApiException(
        'Logout gagal pada server.',
        statusCode: response.statusCode,
      );
    }
  }
}
