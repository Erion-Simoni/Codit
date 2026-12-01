import 'package:firebase_auth/firebase_auth.dart';
import 'mock_auth_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final MockAuthService _mockAuth = MockAuthService();
  final bool useMock = true; // Set to false for production

  Future<String?> signInWithEmail(String email, String password) async {
    if (useMock) {
      return await _mockAuth.signInWithEmail(email, password);
    }

    try {
      final result = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return result.user?.email;
    } catch (e) {
      return null;
    }
  }

  Future<String?> signUpWithEmail(String email, String password) async {
    if (useMock) {
      return await _mockAuth.signUpWithEmail(email, password);
    }

    try {
      final result = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      return result.user?.email;
    } catch (e) {
      return null;
    }
  }

  Future<void> signOut() async {
    if (useMock) {
      await _mockAuth.signOut();
    } else {
      await _auth.signOut();
    }
  }

  Stream<String?> get userChanges {
    if (useMock) {
      return _mockAuth.userChanges;
    }
    return _auth.userChanges().map((user) => user?.email);
  }
}
