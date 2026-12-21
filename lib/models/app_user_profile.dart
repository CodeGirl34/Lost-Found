class UserProfile {
  final String uid;
  final String name;
  final String email;
  final int karma;

  UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.karma = 0,
  });

  factory UserProfile.fromJson(String uid, Map<String, dynamic> json) {
    return UserProfile(
      uid: uid,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      karma: (json['karma'] ?? 0) as int,
    );
  }

  Map<String, dynamic> toJson() => {'name': name, 'email': email, 'karma': karma};
}
