import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/idea.dart';
import '../repositories/app_repository.dart';
import '../state/auth_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'apply_screen.dart';
import 'founder_inbox_screen.dart';
import 'team_board_screen.dart';
import 'edit_idea_screen.dart';

class IdeaDetailsScreen extends StatefulWidget {
  final String ideaId;
  const IdeaDetailsScreen({super.key, required this.ideaId});

  @override
  State<IdeaDetailsScreen> createState() => _IdeaDetailsScreenState();
}

class _IdeaDetailsScreenState extends State<IdeaDetailsScreen> {
  late final Stream<Idea?> _stream = context.read<AppRepository>().watchIdea(widget.ideaId);

  @override
  Widget build(BuildContext context) {
    final me = context.watch<AuthState>().user!;
    return StreamBuilder<Idea?>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(
            appBar: AppBar(),
            body: const Message(icon: Icons.wifi_off, text: 'Could not load this idea.'),
          );
        }
        final idea = snap.data;
        if (idea == null) {
          return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
        }
        final isFounder = idea.founderId == me.uid;
        final isMember = idea.memberIds.contains(me.uid);

        return Scaffold(
          appBar: AppBar(),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              if (idea.imageUrl.isNotEmpty) ...[
                CoverImage(idea.imageUrl, height: 180),
                const SizedBox(height: 16),
              ],
              Text(idea.title, style: AppText.big),
              if (idea.withdrawn)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Pill('Withdrawn by the founder'),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Avatar(idea.founderName),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(idea.founderName, style: AppText.bold),
                        const Text('Founder', style: AppText.muted),
                      ],
                    ),
                  ),
                  Pill(idea.sector),
                ],
              ),
              const SizedBox(height: 20),
              const Text('The problem', style: AppText.title),
              const SizedBox(height: 4),
              Text(idea.problem, style: AppText.muted),
              const SizedBox(height: 16),
              const Text('The solution', style: AppText.title),
              const SizedBox(height: 4),
              Text(idea.solution, style: AppText.muted),
              const SizedBox(height: 20),
              const Text('Open roles', style: AppText.title),
              const SizedBox(height: 8),
              for (final r in idea.roles)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Opacity(
                    opacity: r.isFull ? 0.6 : 1,
                    child: AppCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.title, style: AppText.title.copyWith(fontSize: 16)),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    SeatDots(role: r),
                                    const SizedBox(width: 6),
                                    Text('${r.filled} of ${r.seats} filled', style: AppText.muted),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (r.isFull)
                            const Pill('Closed')
                          else if (!idea.withdrawn && !me.isMentor && !isFounder && !isMember)
                            FilledButton(
                              style: FilledButton.styleFrom(minimumSize: const Size(90, 40)),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => ApplyScreen(idea: idea, role: r)),
                              ),
                              child: const Text('Apply'),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              if (isFounder)
                FilledButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => FounderInboxScreen(idea: idea)),
                  ),
                  child: const Text('See applications'),
                ),
              if (isFounder) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit this idea'),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => EditIdeaScreen(idea: idea)),
                  ),
                ),
              ],
              if (isFounder) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  icon: Icon(idea.withdrawn ? Icons.replay : Icons.visibility_off_outlined),
                  label: Text(idea.withdrawn ? 'Re-open this idea' : 'Withdraw this idea'),
                  onPressed: () async {
                    final repo = context.read<AppRepository>();
                    if (!idea.withdrawn) {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Withdraw this idea?'),
                          content: const Text(
                              'It disappears from Browse and nobody can apply. Your current team keeps its board. You can re-open it later.'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                            FilledButton(
                              style: FilledButton.styleFrom(minimumSize: const Size(90, 44)),
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Withdraw'),
                            ),
                          ],
                        ),
                      );
                      if (ok != true) return;
                    }
                    try {
                      await repo.setIdeaWithdrawn(idea.id, !idea.withdrawn);
                    } catch (_) {
                      if (context.mounted) showSnack(context, 'Could not update. Try again.');
                    }
                  },
                ),
              ],
              if (isFounder || isMember || me.isMentor) ...[
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => TeamBoardScreen(ideaId: idea.id)),
                  ),
                  child: const Text('Open team board'),
                ),
              ],
              if (me.isMentor)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text('Mentors give feedback instead of applying.', style: AppText.muted),
                ),
            ],
          ),
        );
      },
    );
  }
}
