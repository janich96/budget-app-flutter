import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import 'desktop_google_tokens.dart';

/// OAuth client of type "Desktop app" from Google Cloud Console (same project
/// as Firebase). Passed at build time:
///   --dart-define=DESKTOP_GOOGLE_CLIENT_ID=...
///   --dart-define=DESKTOP_GOOGLE_CLIENT_SECRET=...
/// Google does not treat a desktop client secret as confidential, but it is
/// still kept out of the repository.
const _clientId = String.fromEnvironment('DESKTOP_GOOGLE_CLIENT_ID');
const _clientSecret = String.fromEnvironment('DESKTOP_GOOGLE_CLIENT_SECRET');

const _loginTimeout = Duration(minutes: 5);

/// Opens Google sign-in in the system browser and receives the authorization
/// code on a temporary local HTTP server (RFC 8252 loopback redirect + PKCE).
Future<DesktopGoogleTokens> signInWithGoogleInBrowser() async {
  if (_clientId.isEmpty || _clientSecret.isEmpty) {
    throw StateError(
      'Google sign-in is not configured for this build '
      '(DESKTOP_GOOGLE_CLIENT_ID / DESKTOP_GOOGLE_CLIENT_SECRET).',
    );
  }

  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  try {
    final redirectUri = 'http://127.0.0.1:${server.port}';
    final verifier = _randomString(64);
    final challenge = base64UrlEncode(sha256.convert(ascii.encode(verifier)).bytes)
        .replaceAll('=', '');
    final state = _randomString(32);

    final authUri = Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
      'client_id': _clientId,
      'redirect_uri': redirectUri,
      'response_type': 'code',
      'scope': 'openid email profile',
      'code_challenge': challenge,
      'code_challenge_method': 'S256',
      'state': state,
      'prompt': 'select_account',
    });

    if (!await launchUrl(authUri, mode: LaunchMode.externalApplication)) {
      throw StateError('Could not open the browser for Google sign-in.');
    }

    final code = await _waitForCode(server, state).timeout(_loginTimeout);

    final response = await http.post(
      Uri.https('oauth2.googleapis.com', '/token'),
      body: {
        'client_id': _clientId,
        'client_secret': _clientSecret,
        'code': code,
        'code_verifier': verifier,
        'grant_type': 'authorization_code',
        'redirect_uri': redirectUri,
      },
    );
    if (response.statusCode != 200) {
      throw StateError('Google token exchange failed: ${response.body}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final idToken = json['id_token'] as String?;
    if (idToken == null) {
      throw StateError('Google did not return an ID token.');
    }
    return DesktopGoogleTokens(
      idToken: idToken,
      accessToken: json['access_token'] as String?,
    );
  } finally {
    await server.close(force: true);
  }
}

Future<String> _waitForCode(HttpServer server, String expectedState) async {
  await for (final request in server) {
    final params = request.uri.queryParameters;

    // Ignore unrelated requests such as /favicon.ico.
    if (!params.containsKey('code') && !params.containsKey('error')) {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
      continue;
    }

    final error = params['error'];
    final code = params['code'];
    final success = error == null && code != null && params['state'] == expectedState;

    request.response
      ..statusCode = HttpStatus.ok
      ..headers.contentType = ContentType.html
      ..write(_resultPage(success));
    await request.response.close();

    if (error != null) throw StateError('Google sign-in was cancelled: $error');
    if (params['state'] != expectedState) throw StateError('OAuth state mismatch.');
    return code!;
  }
  throw StateError('Sign-in was interrupted.');
}

String _resultPage(bool success) {
  final message = success
      ? 'Вход выполнен. Можно закрыть эту вкладку и вернуться в приложение.<br>'
          'Signed in. You can close this tab and return to the app.'
      : 'Не удалось войти. Вернитесь в приложение и попробуйте снова.<br>'
          'Sign-in failed. Return to the app and try again.';
  return '<!doctype html><html><head><meta charset="utf-8"><title>Budget Tracker</title></head>'
      '<body style="font-family:sans-serif;text-align:center;padding-top:20vh">'
      '<p>$message</p></body></html>';
}

String _randomString(int length) {
  const chars =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
  final random = Random.secure();
  return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
}
