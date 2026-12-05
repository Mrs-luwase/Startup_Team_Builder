import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/idea.dart';
import '../repositories/app_repository.dart';
import '../state/auth_state.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_bar.dart';
import '../widgets/common.dart';
import '../widgets/idea_card.dart';
import 'team_board_screen.dart';

class TeamsTab extends StatelessWidget {
  const TeamsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final me = context.watch<AuthState>().user!;
    final repo = context.read<AppRepository>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: BrandBar(),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
          child: Text(me.isMentor ? 'All teams' : 'My teams', style: AppText.big),
        ),
        if (me.isMentor)
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text('Open a team to read updates and leave feedback.', style: AppText.muted),
          ),
        Expanded(
          child: StreamView<Idea>(
            create: () => repo.watchMyTeams(me),
            emptyText: 'You are not on a team yet.\nPitch an idea or apply to a role.',
            builder: (context, teams) => ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: teams.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => IdeaCard(
                idea: teams[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => TeamBoardScreen(ideaId: teams[i].id)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}