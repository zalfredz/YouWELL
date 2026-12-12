import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:youwell/core/config/app_environment.dart';
import '../domain/auth_gateway.dart';

class SupabaseAuthGateway implements AuthGateway {
  SupabaseAuthGateway(this.client);
  final SupabaseClient client;

  @override
  AuthIdentity? get identity => client.auth.currentUser == null
      ? null
      : AuthIdentity(client.auth.currentUser!.id);

  @override
  Stream<AuthIdentity?> get changes => client.auth.onAuthStateChange.map(
    (event) =>
        event.session == null ? null : AuthIdentity(event.session!.user.id),
  );

  @override
  Future<void> signInWithGoogle() async {
    final launched = await client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb
          ? '${Uri.base.origin}/'
          : AppEnvironment.authRedirectUrl,
      authScreenLaunchMode: kIsWeb
          ? LaunchMode.platformDefault
          : LaunchMode.externalApplication,
      queryParams: const {'prompt': 'select_account'},
    );
    if (!launched) throw StateError('Browser login tidak dapat dibuka.');
  }

  @override
  Future<void> signOut() => client.auth.signOut(scope: SignOutScope.local);

  @override
  Future<void> deleteAccount() async {
    await _deleteOwnPhotos();
    // The server derives the account from the JWT; no ID is sent.
    await client.rpc('delete_youwell_account');
  }

  /// Storage files are not removed by deleting the auth user, so this
  /// account's Community and waiting Meal Snap photos go first. A failure
  /// aborts the deletion.
  Future<void> _deleteOwnPhotos() async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return;
    await deleteAccountPhotos(client, userId);
  }
}

/// Removes an account's Community and Meal Snap photos, which deleting the
/// auth user does not. A failure aborts the deletion.
Future<void> deleteAccountPhotos(SupabaseClient client, String userId) async {
  for (final bucket in const ['community', 'meals']) {
    await _deleteFolder(client, bucket, userId);
  }
}

Future<void> _deleteFolder(
  SupabaseClient client,
  String bucket,
  String userId,
) async {
  final photos = client.storage.from(bucket);
  // list() returns up to 100 files per call; the round cap only stops a
  // loop if a removal were silently refused.
  for (var round = 0; round < 20; round++) {
    final List<FileObject> files;
    try {
      files = await photos.list(path: userId);
    } on StorageException catch (error) {
      // Before the phase 5/9 migration there is no bucket and no photo.
      if (error.statusCode == '404' ||
          error.message.toLowerCase().contains('not found')) {
        return;
      }
      rethrow;
    }
    if (files.isEmpty) return;
    await photos.remove([for (final file in files) '$userId/${file.name}']);
  }
  throw StateError('Photos in $bucket could not be removed');
}
