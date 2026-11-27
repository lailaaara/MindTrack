class UserProfile {
  final String id;
  final String name;
  final String email;
  final String avatarUrl;
  final String bio;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.bio,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Mahasiswa PPB',
      email: json['email'] ?? 'mahasiswa@mindtrack.app',
      avatarUrl: json['avatar_url'] ?? '',
      bio: json['bio'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'avatar_url': avatarUrl,
      'bio': bio,
    };
  }
}

