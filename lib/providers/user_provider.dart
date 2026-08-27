import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Simple mock profile model — in a real app this would come from
/// an auth/profile API instead of being hard-coded.
class UserProfile {
  final String name;
  final String email;
  final String avatarUrl;
  final String memberSince;
  final String city;

  const UserProfile({
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.memberSince,
    required this.city,
  });
}

/// PROVIDER 6 — plain Provider exposing a mocked user profile.
/// Swapping this for a FutureProvider backed by a real auth call
/// later would not require any change to the screens that read it.
final userProfileProvider = Provider<UserProfile>((ref) {
  return const UserProfile(
    name: 'Cédric K.',
    email: 'cedric.k@example.com',
    avatarUrl: 'https://i.pravatar.cc/300?img=12',
    memberSince: 'Membre depuis Janvier 2024',
    city: 'Cotonou, Bénin',
  );
});
