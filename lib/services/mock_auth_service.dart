class MockAuthService {
  static final Map<String, String> _users = {};

  Future<String?> signInWithEmail(String email, String password) async {
    // Simulate network delay
    await Future.delayed(Duration(seconds: 1));
    
    // Check if user exists
    if (_users.containsKey(email) && _users[email] == password) {
      return email; // Return email as user ID
    }
    return null;
  }

  Future<String?> signUpWithEmail(String email, String password) async {
    // Simulate network delay
    await Future.delayed(Duration(seconds: 1));
    
    // Check if user already exists
    if (_users.containsKey(email)) {
      return null; // User already exists
    }
    
    // Register new user
    _users[email] = password;
    return email; // Return email as user ID
  }

  Future<void> signOut() async {
    // Mock sign out - just simulate delay
    await Future.delayed(Duration(milliseconds: 500));
  }

  Stream<String?> get userChanges async* {
    // Mock stream - in real app this would emit user changes
    yield* Stream.value(null);
  }
}
