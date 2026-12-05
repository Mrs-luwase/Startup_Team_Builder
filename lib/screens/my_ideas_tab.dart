import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/application.dart';
import '../models/idea.dart';
import '../repositories/app_repository.dart';
import '../state/auth_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/idea_card.dart';
import 'idea_details_screen.dart';
import 'pitch_idea_screen.dart';
import '../widgets/brand_bar.dart';

class MyIdeasTab extends StatelessWidget {
  const MyIdeasTab({super.key});

  @override
  Widget build(BuildContext context) {
    final me = context.watch<AuthState>().user!;
    final repo = context.read<AppRepository>();

    return DefaultTabController(
      length: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: BrandBar(),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: Text('My ideas', style: AppText.big),
          ),
          const TabBar(
            labelColor: AppColors.green,
            indicatorColor: AppColors.green,
            tabs: [Tab(text: 'My pitches'), Tab(text: 'My applications')],
          ),
          Expanded(
            child: TabBarView(
              children: [
                // ----- pitches -----
                if (me.isMentor)
                  const Message(icon: Icons.school_outlined, text: 'Mentors give feedback on teams.\nOpen the Teams tab to see them all.')
                else
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                        child: FilledButton.icon(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PitchIdeaScreen())),
                          icon: const Icon(Icons.add),
                          label: const Text('Pitch a new idea'),
                        ),
                      ),
                      Expanded(
                        child: StreamView<Idea>(
                          create: () => repo.watchMyPitches(me.uid),
                          emptyText: 'You have not pitched an idea yet.',
                          builder: (context, ideas) => ListView.separated(
                            padding: const EdgeInsets.all(20),
                            itemCount: ideas.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (_, i) => IdeaCard(
                              idea: ideas[i],
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => IdeaDetailsScreen(ideaId: ideas[i].id)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                // ----- applications -----
                if (me.isMentor)
                  const Message(icon: Icons.school_outlined, text: 'Mentors do not apply to teams.')
                else
                  StreamView<Application>(
                    create: () => repo.watchMyApplications(me.uid),
                    emptyText: 'You have not applied to any idea yet.\nBrowse ideas and tap Apply on a role.',
                    builder: (context, apps) => ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: apps.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => _ApplicationTile(app: apps[i], repo: repo),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplicationTile extends StatelessWidget {
  final Application app;
  final AppRepository repo;
  const _ApplicationTile({required this.app, required this.repo});

  @override
  Widget build(BuildContext context) {
    final color = switch (app.status) {
      'accepted' => AppColors.green,
      'rejected' => AppColors.red,
      'withdrawn' => AppColors.muted,
      _ => const Color(0xFF9A7B00),
    };
    return AppCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => IdeaDetailsScreen(ideaId: app.ideaId)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(app.ideaTitle, style: AppText.title)),
              Text(app.status, style: TextStyle(color: color, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 4),
          Text('Role: ${app.roleTitle}', style: AppText.muted),
          if (app.isPending)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () async {
                  try {
                    await repo.withdraw(app.id);
                  } on AppFailure catch (e) {
                    if (context.mounted) showSnack(context, e.message);
                  } catch (_) {
                    if (context.mounted) showSnack(context, 'Could not withdraw. Try again.');
                  }
                },
                child: const Text('Withdraw'),
              ),
            ),
        ],
      ),
    );
  }
}
