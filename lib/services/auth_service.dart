import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class AuthConfigurationException implements Exception {
  final String message;

  const AuthConfigurationException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  const AuthService({this.initializationError});

  final String? initializationError;

  bool get isConfigured => Firebase.apps.isNotEmpty;

  User? get currentUser => _auth?.currentUser;

  String get configurationMessage => initializationError == null
      ? 'Firebase Authentication is unavailable in this build. Add the Android Firebase configuration and initialize Firebase.'
      : 'Firebase could not be initialized. Check the Android Firebase configuration and try again.';

  FirebaseAuth? get _auth {
    if (Firebase.apps.isEmpty) return null;
    return FirebaseAuth.instance;
  }

  Stream<User?> get authStateChanges {
    final auth = _auth;
    if (auth == null) return const Stream<User?>.empty();
    return auth.authStateChanges();
  }

  Future<UserCredential> signIn(String email, String password) async {
    final auth = _auth;
    if (auth == null) {
      throw AuthConfigurationException(configurationMessage);
    }
    return auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> register(
    String name,
    String email,
    String password,
  ) async {
    final auth = _auth;
    if (auth == null) {
      throw AuthConfigurationException(configurationMessage);
    }
    final credential = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw const AuthConfigurationException(
        'Firebase created the account but did not return a user session.',
      );
    }
    await user.updateDisplayName(name);
    return credential;
  }

  Future<void> signOut() async {
    final auth = _auth;
    if (auth == null) throw AuthConfigurationException(configurationMessage);
    await auth.signOut();
  }

  static String messageForError(FirebaseAuthException error) {
    return switch (error.code) {
      'invalid-email' => 'Enter a valid email address.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => 'Email or password is incorrect.',
      'email-already-in-use' => 'An account already uses this email address.',
      'weak-password' =>
        'Choose a stronger password with at least 6 characters.',
      'user-disabled' => 'This account has been disabled.',
      'too-many-requests' => 'Too many attempts. Wait a little and try again.',
      'network-request-failed' =>
        'Could not connect to Firebase. Check your internet connection.',
      'operation-not-allowed' =>
        'Email and password sign-in is not enabled for this Firebase project.',
      _ => 'Authentication failed. Please try again.',
    };
  }
}
