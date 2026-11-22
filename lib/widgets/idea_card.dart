import 'package:flutter/material.dart';

import '../models/idea.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class IdeaCard extends StatelessWidget {
  final Idea idea;
  final VoidCallback onTap;
  const IdeaCard({super.key, required this.idea, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (idea.imageUrl.isNotEmpty) ...[
            CoverImage(idea.imageUrl, height: 120),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(child: Text(idea.title, style: AppText.title)),
              Text(idea.sector, style: AppText.muted),
            ],
          ),
          const SizedBox(height: 6),
          Text(idea.problem, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.muted),
          const SizedBox(height: 14),
          if (idea.isTeamFull)
            const Text('Team full', style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w700))
          else
            Wrap(
              spacing: 18,
              runSpacing: 8,
              children: [
                for (final r in idea.roles)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(r.title, style: AppText.bold),
                      const SizedBox(width: 6),
                      SeatDots(role: r),
                    ],
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
