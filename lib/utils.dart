import 'package:cloud_firestore/cloud_firestore.dart';

DateTime? toDate(dynamic v) => v is Timestamp ? v.toDate() : null;

String timeAgo(DateTime? d) {
  if (d == null) return 'just now';
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inHours < 1) return '${diff.inMinutes} min ago';
  if (diff.inDays < 1) return '${diff.inHours} h ago';
  return '${diff.inDays} d ago';
}

const kSectors = [
  'Kimironko', 'Remera', 'Kacyiru', 'Nyarugenge', 'Nyamirambo',
  'Kicukiro', 'Gikondo', 'Kanombe', 'Gasabo', 'Other',
];
const kRoleTitles = ['Developer', 'Designer', 'Sales', 'Marketing', 'Finance', 'Writer', 'Researcher'];
const kSkills = [
  'Flutter', 'Firebase', 'Figma', 'UI/UX', 'Python', 'Java', 'JavaScript',
  'Sales', 'Marketing', 'Finance', 'Writing', 'Kinyarwanda', 'Research',
];
