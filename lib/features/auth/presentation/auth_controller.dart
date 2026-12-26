import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miani/core/providers.dart';
import 'package:miani/features/auth/domain/app_user.dart';

final authUserProvider = StreamProvider<AppUser>((ref) {
  return ref.watch(authServiceProvider).authStateChanges();
});

final currentUidProvider = Provider<String>((ref) {
  final asyncUser = ref.watch(authUserProvider);
  return asyncUser.maybeWhen(
    data: (user) => user.uid,
    orElse: () => AppUser.guest.uid,
  );
});

final authControllerProvider = Provider<AuthController>(
  (ref) => AuthController(ref),
);

class AuthController {
  AuthController(this._ref);

  final Ref _ref;

  Future<AppUser> signInWithGoogle() =>
      _ref.read(authServiceProvider).signInWithGoogle();

  Future<void> signOut() => _ref.read(authServiceProvider).signOut();
}
