import '../utils.dart';

class Application {
  final String id, ideaId, ideaTitle, founderId, roleTitle;
  final String applicantId, applicantName, message, status;
  final List<String> skills;
  final int hours;
  final DateTime? createdAt;

  final String contactPhone, contactEmail;

  const Application({
    required this.id,
    required this.ideaId,
    required this.ideaTitle,
    required this.founderId,
    required this.roleTitle,
    required this.applicantId,
    required this.applicantName,
    required this.message,
    required this.status,
    required this.skills,
    required this.hours,
    this.createdAt,
    this.contactPhone = '',
    this.contactEmail = '',
  });

  bool get isPending => status == 'pending';

  factory Application.fromMap(String id, Map<String, dynamic> m) => Application(
        id: id,
        ideaId: m['ideaId'] as String? ?? '',
        ideaTitle: m['ideaTitle'] as String? ?? '',
        founderId: m['founderId'] as String? ?? '',
        roleTitle: m['roleTitle'] as String? ?? '',
        applicantId: m['applicantId'] as String? ?? '',
        applicantName: m['applicantName'] as String? ?? '',
        message: m['message'] as String? ?? '',
        status: m['status'] as String? ?? 'pending',
        skills: List<String>.from(m['skills'] as List? ?? []),
        hours: (m['hours'] as num?)?.toInt() ?? 0,
        createdAt: toDate(m['createdAt']),
        contactPhone: m['contactPhone'] as String? ?? '',
        contactEmail: m['contactEmail'] as String? ?? '',
      );
}
