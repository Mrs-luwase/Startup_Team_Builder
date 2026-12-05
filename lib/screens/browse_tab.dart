import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../models/idea.dart';
import '../repositories/app_repository.dart';
import '../state/auth_state.dart';
import '../state/browse_state.dart';
import '../theme/app_theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/idea_card.dart';
import 'idea_details_screen.dart';
import '../widgets/brand_bar.dart';

class BrowseTab extends StatefulWidget {
  const BrowseTab({super.key});

  @override
  State<BrowseTab> createState() => _BrowseTabState();
}

class _BrowseTabState extends State<BrowseTab> {
  bool _people = false;

  @override
  Widget build(BuildContext context) {
    final me = context.watch<AuthState>().user!;
    final repo = context.read<AppRepository>();
    final filter = context.watch<BrowseState>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
          child: Row(
            children: [
              Expanded(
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
                    Text(
                      'Hi, ${me.name.split(' ').first}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.green,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Who needs a team?', style: AppText.big),
                  ],
                ),
              ),
              Avatar(me.name, size: 48),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                _segment('Ideas looking for people', !_people, () => setState(() => _people = false)),
                _segment('People looking for ideas', _people, () => setState(() => _people = true)),
              ],
            ),
          ),
        ),
        if (!_people) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: TextField(
              onChanged: filter.setQuery,
              decoration: const InputDecoration(
                hintText: 'Search by skill or problem',
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: filter.clearSector,
                    child: Pill('All', selected: filter.sector == null),
                  ),
                ),
                for (final s in kSectors)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => filter.toggleSector(s),
                      child: Pill(s, selected: filter.sector == s),
                    ),
                  ),
              ],
            ),
          ),
        ],
        Expanded(
          child: _people
              ? _PeopleList(repo: repo)
              : StreamView<Idea>(
                  create: repo.watchIdeas,
                  emptyText: 'No ideas yet. Be the first to pitch one from the My ideas tab.',
                  builder: (context, ideas) {
                    final q = filter.query.toLowerCase();
                    final shown = ideas.where((i) {
                      if (i.withdrawn) {
                        return false;
                      }

                      final okSector = filter.sector == null || i.sector == filter.sector;
                      final okText = q.isEmpty ||
                          i.title.toLowerCase().contains(q) ||
                          i.problem.toLowerCase().contains(q) ||
                          i.roles.any((r) => r.title.toLowerCase().contains(q));
                      return okSector && okText;
                    }).toList();
                    if (shown.isEmpty) {
                      return const Message(icon: Icons.search_off, text: 'No ideas match your search.');
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      itemCount: shown.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => IdeaCard(
                        idea: shown[i],
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => IdeaDetailsScreen(ideaId: shown[i].id)),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _segment(String text, bool on, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: on ? AppColors.green : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: on ? Colors.white : AppColors.muted),
          ),
        ),
      ),
    );
  }
}

class _PeopleList extends StatelessWidget {
  final AppRepository repo;
  const _PeopleList({required this.repo});

  @override
  Widget build(BuildContext context) {
    return StreamView<AppUser>(
      create: repo.watchPeople,
      emptyText: 'Nobody has said they are looking for a team yet.\nTurn it on in your Profile tab.',
      builder: (context, people) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        itemCount: people.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final p = people[i];
          return AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Avatar(p.name, photoUrl: p.photoUrl),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name, style: AppText.title),
                      const SizedBox(height: 8),
                      if (p.skills.isEmpty)
                        const Text('No skills listed yet', style: AppText.muted)
                      else
                        Wrap(spacing: 6, runSpacing: 6, children: [for (final s in p.skills) Pill(s)]),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
