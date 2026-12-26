/// Authenticated user profile or guest placeholder.
class AppUser {
  const AppUser({
    required this.uid,
    this.displayName,
    this.email,
    this.photoUrl,
    this.isGuest = false,
  });

  final String uid;
  final String? displayName;
  final String? email;
  final String? photoUrl;
  final bool isGuest;

  static const AppUser guest = AppUser(uid: 'guest', isGuest: true);
}
