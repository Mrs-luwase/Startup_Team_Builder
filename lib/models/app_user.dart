class AppUser {
  final String uid;
  final String name;
  final String role; // 'builder' or 'mentor'
  final List<String> skills;
  final bool lookingForTeam;
  final String photoUrl;

  const AppUser({
    required this.uid,
    required this.name,
    required this.role,
    this.skills = const [],
    this.lookingForTeam = false,
    this.photoUrl = '',
  });

  bool get isMentor => role == 'mentor';

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      name: map['name'] as String? ?? '',
      role: map['role'] as String? ?? 'builder',
      skills: List<String>.from(map['skills'] as List? ?? []),
      lookingForTeam: map['lookingForTeam'] as bool? ?? false,
      photoUrl: map['photoUrl'] as String? ?? '',
    );
  }
}
