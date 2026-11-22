import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../models/idea.dart';
import '../models/team_items.dart';
import '../repositories/app_repository.dart';
import '../state/auth_state.dart';
import '../theme/app_theme.dart';
import '../utils.dart';
import '../widgets/common.dart';

class TeamBoardScreen extends StatefulWidget {
  final String ideaId;
  const TeamBoardScreen({super.key, required this.ideaId});

  @override
  State<TeamBoardScreen> createState() => _TeamBoardScreenState();
}

class _TeamBoardScreenState extends State<TeamBoardScreen> {
  late final AppRepository _repo = context.read<AppRepository>();
  late final Stream<Idea?> _idea = _repo.watchIdea(widget.ideaId);
  late final Stream<List<TeamUpdate>> _updates = _repo.watchUpdates(widget.ideaId);

  Future<void> _postUpdate(AppUser me) async {
    final text = TextEditingController();
    int hours = 2;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Post an update', style: AppText.title),
              const SizedBox(height: 12),
              TextField(
                controller: text,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'What did you do for the team?'),
              ),
              const SizedBox(height: 14),
              const Text('Hours you gave to the team', style: AppText.bold),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final h in [0, 1, 2, 3, 4, 6, 8])
                    GestureDetector(
                      onTap: () => setSheet(() => hours = h),
                      child: Pill('$h h', selected: hours == h),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () {
                  if (text.text.trim().length < 5) return;
                  Navigator.pop(ctx, true);
                },
                child: const Text('Post'),
              ),
            ],
          ),
        ),
      ),
    );
    final msg = text.text.trim();
    text.dispose();
    if (ok != true) return;
    try {
      await _repo.postUpdate(widget.ideaId, me, msg, hours);
    } catch (_) {
      if (mounted) showSnack(context, 'Could not post your update. Try again.');
    }
  }

  Future<void> _addFeedback(AppUser me) async {
    final text = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Mentor feedback'),
        content: TextField(
          controller: text,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'What should this team do next?'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (text.text.trim().length < 5) return;
              Navigator.pop(ctx, true);
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
    final msg = text.text.trim();
    text.dispose();
    if (ok != true) return;
    try {
      await _repo.addFeedback(widget.ideaId, me, msg);
    } catch (_) {
      if (mounted) showSnack(context, 'Could not send feedback. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = context.watch<AuthState>().user!;
    return StreamBuilder<Idea?>(
      stream: _idea,
      builder: (context, snap) {
        final idea = snap.data;
        if (idea == null) {
          return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
        }
        final isMember = idea.memberIds.contains(me.uid);
        return Scaffold(
          appBar: AppBar(title: Text(idea.title)),
          floatingActionButton: isMember
              ? FloatingActionButton.extended(
                  onPressed: () => _postUpdate(me),
                  backgroundColor: AppColors.yellow,
                  foregroundColor: AppColors.ink,
                  icon: const Icon(Icons.edit),
                  label: const Text('Post update'),
                )
              : null,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
            children: [
              // ---- contribution hours ----
              StreamBuilder<List<TeamUpdate>>(
                stream: _updates,
                builder: (context, s) {
                  final list = s.data ?? [];
                  final total = list.fold<int>(0, (sum, u) => sum + u.hours);
                  return Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Team contribution', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text('$total hours', style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800)),
                        const Text('Time members gave to the team, in the spirit of Umuganda.',
                            style: TextStyle(color: Color(0xFFCFE3D6), fontSize: 12)),
                      ],
                    ),
                  );
                },
              ),
              // ---- members ----
              const SizedBox(height: 22),
              const Text('Who holds what', style: AppText.title),
              const SizedBox(height: 8),
              StreamView<Member>(
                create: () => _repo.watchMembers(widget.ideaId),
                builder: (context, members) => Column(
                  children: [
                    for (final m in members)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AppCard(
                          child: Row(
                            children: [
                              Avatar(m.name),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(m.name, style: AppText.bold.copyWith(fontSize: 14)),
                                    Text(m.roleTitle, style: AppText.muted),
                                  ],
                                ),
                              ),
                              const Icon(Icons.circle, size: 12, color: AppColors.green),
                            ],
                          ),
                        ),
                      ),
                    for (final r in idea.roles.where((r) => !r.isFull))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AppCard(
                          color: const Color(0xFFFFFBE5),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(r.title, style: AppText.bold.copyWith(fontSize: 14)),
                                    Text('${r.seats - r.filled} seat(s) still open', style: AppText.muted),
                                  ],
                                ),
                              ),
                              SeatDots(role: r),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // ---- updates ----
              const SizedBox(height: 18),
              const Text('Updates', style: AppText.title),
              const SizedBox(height: 8),
              StreamView<TeamUpdate>(
                create: () => _repo.watchUpdates(widget.ideaId),
                emptyText: 'No updates yet. Members can post one with the button below.',
                builder: (context, list) => Column(
                  children: [
                    for (final u in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(u.text, style: const TextStyle(fontSize: 14, height: 1.4)),
                              const SizedBox(height: 8),
                              Text('${u.authorName}, ${timeAgo(u.createdAt)}${u.hours > 0 ? ', ${u.hours} h given' : ''}',
                                  style: AppText.muted),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // ---- mentor feedback ----
              const SizedBox(height: 18),
              Row(
                children: [
                  const Expanded(child: Text('Mentor feedback', style: AppText.title)),
                  if (me.isMentor) TextButton(onPressed: () => _addFeedback(me), child: const Text('Add feedback')),
                ],
              ),
              StreamView<MentorNote>(
                create: () => _repo.watchNotes(widget.ideaId),
                emptyText: 'No feedback yet.',
                builder: (context, notes) => Column(
                  children: [
                    for (final n in notes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(n.text, style: const TextStyle(fontSize: 14, height: 1.4)),
                              const SizedBox(height: 8),
                              Text('${n.mentorName}, ${timeAgo(n.createdAt)}',
                                  style: const TextStyle(color: AppColors.green, fontSize: 12, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
