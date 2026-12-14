import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

typedef FirebaseInitializer = Future<void> Function();

class FirebaseStartupService {
  final FirebaseInitializer _initialize;

  const FirebaseStartupService({FirebaseInitializer? initialize})
    : _initialize = initialize ?? _initializeFirebase;

  Future<String?> initialize() async {
    try {
      await _initialize();
      return null;
    } on FirebaseException catch (error) {
      _logFailure(error.code);
      return error.code;
    } on PlatformException catch (error) {
      _logFailure(error.code);
      return error.code;
    } on MissingPluginException catch (error) {
      final code = error.message ?? 'missing-plugin';
      _logFailure(code);
      return code;
    }
  }

  static Future<void> _initializeFirebase() async {
    await Firebase.initializeApp();
  }

  static void _logFailure(String code) {
    debugPrint(
      'Firebase initialization failed ($code); authentication is unavailable.',
    );
  }
}
