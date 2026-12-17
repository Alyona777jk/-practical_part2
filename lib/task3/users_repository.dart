import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'user.dart';

class UsersFetchException implements Exception {
  final String message;
  const UsersFetchException(this.message);

  @override
  String toString() => message;
}

class UsersResult {
  final List<User> users;
  final bool isFromCache;

  const UsersResult({required this.users, this.isFromCache = false});
}

class UsersRepository {
  static const String _endpoint = 'https://jsonplaceholder.typicode.com/users';
  static const String _cacheKey = 'cached_users_json';
  static const Duration _timeout = Duration(seconds: 5);

  final http.Client _client;
  final SharedPreferences? _prefs;

  UsersRepository({
    http.Client? client,
    this._prefs,
  })  : _client = client ?? http.Client();
        

  Future<SharedPreferences> _getPrefs() async =>
      _prefs ?? await SharedPreferences.getInstance();

  Future<UsersResult> fetchUsers() async {
    try {
      final response = await _client
          .get(Uri.parse(_endpoint))
          .timeout(_timeout);

      if (response.statusCode != 200) {
        throw UsersFetchException('Помилка сервера: статус ${response.statusCode}');
      }

      final prefs = await _getPrefs();
      await prefs.setString(_cacheKey, response.body);

      final users = _parseUsers(response.body);
      return UsersResult(users: users, isFromCache: false);
    } on TimeoutException {
      return _loadFromCacheOrThrow('Перевищено час очікування (5 сек).');
    } on SocketException {
      return _loadFromCacheOrThrow('Немає підключення до мережі.');
    } on UsersFetchException {
      rethrow;
    } catch (e) {
      return _loadFromCacheOrThrow('Не вдалося завантажити дані: $e');
    }
  }

  Future<UsersResult> _loadFromCacheOrThrow(String errorMessage) async {
    final prefs = await _getPrefs();
    final cached = prefs.getString(_cacheKey);

    if (cached != null && cached.isNotEmpty) {
      return UsersResult(users: _parseUsers(cached), isFromCache: true);
    }
    throw UsersFetchException(errorMessage);
  }

  List<User> _parseUsers(String rawJson) {
    final decoded = jsonDecode(rawJson) as List<dynamic>;
    return decoded
        .map((e) => User.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
