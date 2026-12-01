import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../models/application.dart';
import '../repositories/app_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/links.dart';

class ApplicantProfileScreen extends StatelessWidget {
  final Application app;
  const ApplicantProfileScreen({super.key, required this.app});

  Widget _copyRow(BuildContext context, IconData icon, String value) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: AppColors.green),
    title: Text(value),
    trailing: IconButton(icon: const Icon(Icons.copy, size: 20), onPressed: () => copyText(context, value)),
  );

  @override
  Widget build(BuildContext context) {
    final repo = context.read<AppRepository>();
    return Scaffold(
      appBar: AppBar(title: Text(app.applicantName)),
      body: StreamBuilder<AppUser?>(
        stream: repo.watchUser(app.applicantId),
        builder: (context, snap) {
          if (snap.hasError) {
            return const Message(icon: Icons.wifi_off, text: 'Could not load this profile.');
          }
          final u = snap.data;
          if (u == null) return const Center(child: CircularProgressIndicator());
          final accepted = app.status == 'accepted';
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(children: [
                Avatar(u.name, size: 64, photoUrl: u.photoUrl),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(u.name, style: AppText.title),
                    if (u.headline.isNotEmpty) Text(u.headline, style: AppText.muted),
                  ]),
                ),
              ]),
              if (u.bio.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(u.bio, style: const TextStyle(fontSize: 14, height: 1.4)),
              ],
              const SizedBox(height: 18),
              const Text('Skills', style: AppText.bold),
              const SizedBox(height: 8),
              u.skills.isEmpty
                  ? const Text('None listed', style: AppText.muted)
                  : Wrap(spacing: 6, runSpacing: 6, children: [for (final s in u.skills) Pill(s)]),
              if (u.portfolioUrl.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Text('Portfolio', style: AppText.bold),
                TextButton.icon(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
                  onPressed: () => openLink(context, u.portfolioUrl),
                  icon: const Icon(Icons.link),
                  label: Text(u.portfolioUrl, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ],
              const SizedBox(height: 18),
              const Text('Certificates', style: AppText.bold),
              const SizedBox(height: 4),
              if (u.certificates.isEmpty)
                const Text('None listed', style: AppText.muted)
              else
                for (final c in u.certificates)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.workspace_premium_outlined, color: AppColors.green),
                    title: Text(c.title),
                    subtitle: Text(c.link.isEmpty ? 'No verification link' : 'Tap to verify', style: AppText.muted),
                    onTap: c.link.isEmpty ? null : () => openLink(context, c.link),
                  ),
              const SizedBox(height: 18),
              const Text('Contact', style: AppText.bold),
              const SizedBox(height: 4),
              if (!accepted)
                const Text('Contact details unlock when you accept this person.', style: AppText.muted)
              else if (app.contactPhone.isEmpty && app.contactEmail.isEmpty)
                const Text('This person did not add contact details.', style: AppText.muted)
              else ...[
                  if (app.contactPhone.isNotEmpty) _copyRow(context, Icons.phone_outlined, app.contactPhone),
                  if (app.contactEmail.isNotEmpty) _copyRow(context, Icons.email_outlined, app.contactEmail),
                ],
            ],
          );
        },
      ),
    );
  }
}