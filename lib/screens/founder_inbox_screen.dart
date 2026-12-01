import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/application.dart';
import '../models/idea.dart';
import '../repositories/app_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'applicant_profile_screen.dart';

class FounderInboxScreen extends StatelessWidget {
  final Idea idea;
  const FounderInboxScreen({super.key, required this.idea});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<AppRepository>();
    return Scaffold(
      appBar: AppBar(title: Text(idea.title)),
      body: StreamView<Application>(
        create: () => repo.watchIdeaApplications(idea.id, idea.founderId),
        emptyText: 'No applications yet.\nShare your idea so people can find it.',
        builder: (context, apps) => ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: apps.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => _Tile(app: apps[i], repo: repo),
        ),
      ),
    );
  }
}

class _Tile extends StatefulWidget {
  final Application app;
  final AppRepository repo;
  const _Tile({required this.app, required this.repo});

  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, String done) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) showSnack(context, done);
    } on AppFailure catch (e) {
      if (mounted) showSnack(context, e.message);
    } catch (_) {
      if (mounted) showSnack(context, 'Something went wrong. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.app;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(a.applicantName),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.applicantName, style: AppText.title.copyWith(fontSize: 16)),
                    Text('Wants to be ${a.roleTitle}, about ${a.hours} h/week', style: AppText.muted),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 6, runSpacing: 6, children: [for (final s in a.skills) Pill(s)]),
          const SizedBox(height: 10),
          Text(a.message, style: const TextStyle(fontSize: 14, height: 1.4)),
          const SizedBox(height: 12),

          TextButton.icon(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => ApplicantProfileScreen(app: a))),
            icon: const Icon(Icons.person_search_outlined),
            label: const Text('View profile and certificates'),
          ),
          const SizedBox(height: 4),

          if (a.isPending)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                    onPressed: _busy ? null : () => _run(() => widget.repo.reject(a.id), 'Application rejected.'),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                    onPressed: _busy ? null : () => _run(() => widget.repo.accept(a), '${a.applicantName} joined the team.'),
                    child: const Text('Accept'),
                  ),
                ),
              ],
            )
          else
            Text('Status: ${a.status}', style: AppText.bold),
        ],
      ),
    );
  }
}
