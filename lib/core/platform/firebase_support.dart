import 'package:flutter/foundation.dart';

/// FlutterFire (firebase_core, firebase_auth, cloud_firestore) не поддерживает Linux.
/// Там приложение работает с Firebase через REST API: вход — Identity Toolkit,
/// данные — Firestore REST. На остальных платформах — обычные плагины FlutterFire.
bool get usesFirebaseRest => !kIsWeb && defaultTargetPlatform == TargetPlatform.linux;
