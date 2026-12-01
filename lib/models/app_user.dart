class Cert {
  final String title;
  final String link;
  const Cert({required this.title, this.link = ''});

  Map<String, String> toMap() => {'title': title, 'link': link};

  factory Cert.fromMap(Map<String, dynamic> m) =>
      Cert(title: m['title'] as String? ?? '', link: m['link'] as String? ?? '');
}

class AppUser {
  final String uid;
  final String name;
  final String role; // 'builder' or 'mentor'
  final List<String> skills;
  final bool lookingForTeam;
  final String photoUrl;
  final String headline;
  final String bio;
  final String portfolioUrl;
  final List<Cert> certificates;

  const AppUser({
    required this.uid,
    required this.name,
    required this.role,
    this.skills = const [],
    this.lookingForTeam = false,
    this.photoUrl = '',
    this.headline = '',
    this.bio = '',
    this.portfolioUrl = '',
    this.certificates = const [],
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
      headline: map['headline'] as String? ?? '',
      bio: map['bio'] as String? ?? '',
      portfolioUrl: map['portfolioUrl'] as String? ?? '',
      certificates: (map['certificates'] as List? ?? [])
          .map((c) => Cert.fromMap(Map<String, dynamic>.from(c as Map)))
          .toList(),
    );
  }
}