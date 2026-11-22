import '../utils.dart';

class Member {
  final String uid, name, roleTitle;
  const Member({required this.uid, required this.name, required this.roleTitle});
  factory Member.fromMap(String uid, Map<String, dynamic> m) => Member(
        uid: uid,
        name: m['name'] as String? ?? '',
        roleTitle: m['roleTitle'] as String? ?? '',
      );
}

/// A progress update. `hours` = time the member gave to the team (Umuganda spirit).
class TeamUpdate {
  final String id, text, authorName;
  final int hours;
  final DateTime? createdAt;
  const TeamUpdate({required this.id, required this.text, required this.authorName, required this.hours, this.createdAt});
  factory TeamUpdate.fromMap(String id, Map<String, dynamic> m) => TeamUpdate(
        id: id,
        text: m['text'] as String? ?? '',
        authorName: m['authorName'] as String? ?? '',
        hours: (m['hours'] as num?)?.toInt() ?? 0,
        createdAt: toDate(m['createdAt']),
      );
}

class MentorNote {
  final String id, text, mentorName;
  final DateTime? createdAt;
  const MentorNote({required this.id, required this.text, required this.mentorName, this.createdAt});
  factory MentorNote.fromMap(String id, Map<String, dynamic> m) => MentorNote(
        id: id,
        text: m['text'] as String? ?? '',
        mentorName: m['mentorName'] as String? ?? '',
        createdAt: toDate(m['createdAt']),
      );
}
