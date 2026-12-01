import '../utils.dart';

class Role {
  final String title;
  final int seats;
  final int filled;
  const Role({required this.title, required this.seats, required this.filled});

  bool get isFull => filled >= seats;

  Map<String, dynamic> toMap() => {'title': title, 'seats': seats, 'filled': filled};

  factory Role.fromMap(Map<String, dynamic> m) => Role(
        title: m['title'] as String? ?? '',
        seats: (m['seats'] as num?)?.toInt() ?? 1,
        filled: (m['filled'] as num?)?.toInt() ?? 0,
      );
}

class Idea {
  final String id;
  final String title;
  final String problem;
  final String solution;
  final String sector;
  final String founderId;
  final String founderName;
  final List<Role> roles;
  final List<String> memberIds;
  final String imageUrl;
  final DateTime? createdAt;
  final bool withdrawn;

  const Idea({
    required this.id,
    required this.title,
    required this.problem,
    required this.solution,
    required this.sector,
    required this.founderId,
    required this.founderName,
    required this.roles,
    required this.memberIds,
    this.imageUrl = '',
    this.createdAt,
    this.withdrawn = false,
  });

  bool get isTeamFull => roles.every((r) => r.isFull);

  factory Idea.fromMap(String id, Map<String, dynamic> m) {
    final raw = m['roles'] as List? ?? [];
    return Idea(
      id: id,
      title: m['title'] as String? ?? '',
      problem: m['problem'] as String? ?? '',
      solution: m['solution'] as String? ?? '',
      sector: m['sector'] as String? ?? '',
      founderId: m['founderId'] as String? ?? '',
      founderName: m['founderName'] as String? ?? '',
      roles: raw.map((r) => Role.fromMap(Map<String, dynamic>.from(r as Map))).toList(),
      memberIds: List<String>.from(m['memberIds'] as List? ?? []),
      imageUrl: m['imageUrl'] as String? ?? '',
      createdAt: toDate(m['createdAt']),
      withdrawn: m['withdrawn'] as bool? ?? false,
    );
  }
}
