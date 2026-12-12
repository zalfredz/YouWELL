class AuthIdentity {
  const AuthIdentity(this.id);
  final String id;
}

/// SDK-independent boundary: auth state and errors can be tested offline.
abstract interface class AuthGateway {
  AuthIdentity? get identity;
  Stream<AuthIdentity?> get changes;
  Future<void> signInWithGoogle();
  Future<void> signOut();

  /// Deletes the signed-in account and, by cascade, all its server data.
  Future<void> deleteAccount();
}
