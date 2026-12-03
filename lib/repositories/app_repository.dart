import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/application.dart';
import '../models/idea.dart';
import '../models/team_items.dart';

class AppFailure implements Exception {
  final String message;
  AppFailure(this.message);
}

/// All Firestore reads and writes for ideas, applications and teams.
class AppRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ideas => _db.collection('ideas');
  CollectionReference<Map<String, dynamic>> get _apps => _db.collection('applications');
  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');

  List<T> _newestFirst<T>(List<T> list, DateTime? Function(T) date) {
    final now = DateTime.now();
    list.sort((a, b) => (date(b) ?? now).compareTo(date(a) ?? now));
    return list;
  }

  // ---------- ideas ----------
  Stream<List<Idea>> _ideaList(Query<Map<String, dynamic>> q) => q.snapshots().map((s) =>
      _newestFirst(s.docs.map((d) => Idea.fromMap(d.id, d.data())).toList(), (i) => i.createdAt));

  Stream<List<Idea>> watchIdeas() => _ideaList(_ideas);
  Stream<List<Idea>> watchMyPitches(String uid) => _ideaList(_ideas.where('founderId', isEqualTo: uid));
  Stream<List<Idea>> watchMyTeams(AppUser u) =>
      u.isMentor ? _ideaList(_ideas) : _ideaList(_ideas.where('memberIds', arrayContains: u.uid));

  Stream<Idea?> watchIdea(String id) =>
      _ideas.doc(id).snapshots().map((d) => d.exists ? Idea.fromMap(d.id, d.data()!) : null);

  Future<void> createIdea({
    required AppUser user,
    required String title,
    required String problem,
    required String solution,
    required String sector,
    required List<Role> roles,
    String imageUrl = '',
  }) async {
    final ref = _ideas.doc();
    final batch = _db.batch();
    batch.set(ref, {
      'title': title,
      'problem': problem,
      'solution': solution,
      'sector': sector,
      'founderId': user.uid,
      'founderName': user.name,
      'roles': roles.map((r) => r.toMap()).toList(),
      'memberIds': [user.uid],
      'imageUrl': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(ref.collection('members').doc(user.uid), {
      'name': user.name,
      'roleTitle': 'Founder',
      'joinedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  Future<void> updateIdea(
      String id, {
        required String title,
        required String problem,
        required String solution,
        required String sector,
        String? imageUrl,
      }) =>
      _ideas.doc(id).update({
        'title': title,
        'problem': problem,
        'solution': solution,
        'sector': sector,
        if (imageUrl != null) 'imageUrl': imageUrl,
      });

  // ---------- people ----------
  Stream<List<AppUser>> watchPeople() => _users
      .where('lookingForTeam', isEqualTo: true)
      .snapshots()
      .map((s) => s.docs.map((d) => AppUser.fromMap(d.id, d.data())).toList());

  Stream<AppUser?> watchUser(String uid) =>
      _users.doc(uid).snapshots().map((d) => d.exists ? AppUser.fromMap(d.id, d.data()!) : null);

  Future<void> setPhoto(String uid, String url) => _users.doc(uid).update({'photoUrl': url});

  Future<void> saveProfile(String uid, {required List<String> skills, required bool lookingForTeam}) =>
      _users.doc(uid).update({'skills': skills, 'lookingForTeam': lookingForTeam});

  Future<void> saveDetails(String uid,
      {required String headline, required String bio, required String portfolioUrl}) =>
      _users.doc(uid).update({'headline': headline, 'bio': bio, 'portfolioUrl': portfolioUrl});

  Future<void> saveCertificates(String uid, List<Cert> certs) =>
      _users.doc(uid).update({'certificates': certs.map((c) => c.toMap()).toList()});


  DocumentReference<Map<String, dynamic>> _contactDoc(String uid) =>
      _users.doc(uid).collection('private').doc('contact');

  Future<Map<String, String>> getContact(String uid) async {
    final m = (await _contactDoc(uid).get()).data() ?? {};
    return {'phone': m['phone'] as String? ?? '', 'email': m['email'] as String? ?? ''};
  }

  Future<void> saveContact(String uid, {required String phone, required String email}) =>
      _contactDoc(uid).set({'phone': phone, 'email': email});

  // ---------- applications ----------
  Stream<List<Application>> _appList(Query<Map<String, dynamic>> q) => q.snapshots().map((s) =>
      _newestFirst(s.docs.map((d) => Application.fromMap(d.id, d.data())).toList(), (a) => a.createdAt));

  Stream<List<Application>> watchMyApplications(String uid) =>
      _appList(_apps.where('applicantId', isEqualTo: uid));

  Stream<List<Application>> watchIdeaApplications(String ideaId, String founderId) =>
      _appList(_apps.where('founderId', isEqualTo: founderId).where('ideaId', isEqualTo: ideaId));

  Future<void> apply({
    required Idea idea,
    required AppUser user,
    required String roleTitle,
    required List<String> skills,
    required String message,
    required int hours,
  }) async {

    // One application per person per idea.
    final ref = _apps.doc('${idea.id}_${user.uid}');
    final old = await ref.get();
    if (old.exists) {
      final st = old.data()!['status'];
      if (st == 'pending' || st == 'accepted') {
        throw AppFailure('You already applied to this idea.');
      }
    }
    final contact = await getContact(user.uid);

    await ref.set({
      'ideaId': idea.id,
      'ideaTitle': idea.title,
      'founderId': idea.founderId,
      'roleTitle': roleTitle,
      'applicantId': user.uid,
      'applicantName': user.name,
      'skills': skills,
      'message': message,
      'hours': hours,
      'contactPhone': contact['phone'],
      'contactEmail': contact['email'],
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
  Future<void> _closePending(String appId, String newStatus) async {
    final ref = _apps.doc(appId);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) throw AppFailure('This application no longer exists.');
      if (snap.data()!['status'] != 'pending') {
        throw AppFailure('This application was already handled.');
      }
      tx.update(ref, {'status': newStatus});
    });
  }

  Future<void> withdraw(String appId) => _closePending(appId, 'withdrawn');
  Future<void> reject(String appId) => _closePending(appId, 'rejected');

  Future<void> accept(Application a) async {
    final ideaRef = _ideas.doc(a.ideaId);
    final appRef = _apps.doc(a.id);
    final memberRef = ideaRef.collection('members').doc(a.applicantId);

    await _db.runTransaction((tx) async {
      final ideaSnap = await tx.get(ideaRef);
      final appSnap = await tx.get(appRef);
      if (!ideaSnap.exists || !appSnap.exists) {
        throw AppFailure('This idea or application no longer exists.');
      }
      if (ideaSnap.data()!['withdrawn'] == true) {
        throw AppFailure('This idea is withdrawn. Re-open it first.');
      }
      if (appSnap.data()!['status'] != 'pending') {
        throw AppFailure('This application was already handled.');
      }

      final roles = (ideaSnap.data()!['roles'] as List)
          .map((r) => Map<String, dynamic>.from(r as Map))
          .toList();
      final i = roles.indexWhere((r) => r['title'] == a.roleTitle);
      if (i < 0) throw AppFailure('That role no longer exists.');
      final seats = (roles[i]['seats'] as num).toInt();
      final filled = (roles[i]['filled'] as num).toInt();
      if (filled >= seats) throw AppFailure('No seats left for ${a.roleTitle}.');

      roles[i]['filled'] = filled + 1;
      tx.update(ideaRef, {
        'roles': roles,
        'memberIds': FieldValue.arrayUnion([a.applicantId]),
      });
      tx.update(appRef, {'status': 'accepted'});
      tx.set(memberRef, {
        'name': a.applicantName,
        'roleTitle': a.roleTitle,
        'joinedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // ---------- team board ----------
  Stream<List<Member>> watchMembers(String ideaId) => _ideas
      .doc(ideaId)
      .collection('members')
      .snapshots()
      .map((s) => s.docs.map((d) => Member.fromMap(d.id, d.data())).toList());

  Stream<List<TeamUpdate>> watchUpdates(String ideaId) =>
      _ideas.doc(ideaId).collection('updates').snapshots().map((s) => _newestFirst(
          s.docs.map((d) => TeamUpdate.fromMap(d.id, d.data())).toList(), (u) => u.createdAt));

  Stream<List<MentorNote>> watchNotes(String ideaId) =>
      _ideas.doc(ideaId).collection('feedback').snapshots().map((s) => _newestFirst(
          s.docs.map((d) => MentorNote.fromMap(d.id, d.data())).toList(), (n) => n.createdAt));

  Future<void> postUpdate(String ideaId, AppUser u, String text, int hours) =>
      _ideas.doc(ideaId).collection('updates').add({
        'text': text,
        'hours': hours,
        'authorId': u.uid,
        'authorName': u.name,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> addFeedback(String ideaId, AppUser mentor, String text) =>
      _ideas.doc(ideaId).collection('feedback').add({
        'text': text,
        'mentorId': mentor.uid,
        'mentorName': mentor.name,
        'createdAt': FieldValue.serverTimestamp(),
      });
  Future<void> setIdeaWithdrawn(String id, bool value) =>
      _ideas.doc(id).update({'withdrawn': value});
}
