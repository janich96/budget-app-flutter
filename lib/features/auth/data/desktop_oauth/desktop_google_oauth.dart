import 'package:flutter/foundation.dart';

export 'desktop_google_oauth_stub.dart'
    if (dart.library.io) 'desktop_google_oauth_io.dart';
export 'desktop_google_tokens.dart';

/// google_sign_in has no Windows/Linux implementation, and on macOS it needs
/// keychain sharing (a signed build). Desktop platforms sign in through the
/// system browser instead (OAuth 2.0 loopback flow with PKCE).
bool get usesDesktopGoogleOAuth =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux);
