import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/app_update.dart';

/// Последний релиз в GitHub, если он новее запущенной сборки; иначе null.
///
/// Без авторизации GitHub даёт 60 запросов в час с одного адреса — для проверки
/// при запуске приложения этого с запасом.
Future<AppUpdate?> fetchNewerRelease(http.Client client, UpdateConfig config) async {
  final http.Response response;
  try {
    response = await client.get(
      Uri.https('api.github.com', '/repos/${config.repo}/releases/latest'),
      headers: const {'Accept': 'application/vnd.github+json', 'X-GitHub-Api-Version': '2022-11-28'},
    ).timeout(const Duration(seconds: 20));
  } catch (e) {
    throw UpdateException(UpdateError.network, e);
  }
  // 404 — релизов ещё нет.
  if (response.statusCode == 404) return null;
  if (response.statusCode != 200) throw UpdateException(UpdateError.network, 'GitHub ${response.statusCode}');

  final json = jsonDecode(utf8.decode(response.bodyBytes));
  if (json is! Map<String, dynamic>) return null;
  final update = AppUpdate.fromGitHubRelease(json, config.assetName!);
  return update != null && update.build > config.currentBuild ? update : null;
}
