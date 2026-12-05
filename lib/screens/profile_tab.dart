import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../repositories/app_repository.dart';
import '../services/cloudinary_service.dart';
import '../state/auth_state.dart';
import '../theme/app_theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/links.dart';
import 'edit_profile_screen.dart';
import '../widgets/brand_bar.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  late final AppRepository _repo = context.read<AppRepository>();
  late final String _uid = context.read<AuthState>().user!.uid;
  late final Stream<AppUser?> _stream = _repo.watchUser(_uid);
  bool _uploading = false;

  Future<void> _changePhoto() async {
    final cloud = context.read<CloudinaryService>();
    try {
      final file = await cloud.pick();
      if (file == null) return;
      setState(() => _uploading = true);
      final url = await cloud.upload(file);
      await _repo.setPhoto(_uid, url);
    } on UploadFailure catch (e) {
      if (mounted) showSnack(context, e.message);
    } catch (_) {
      if (mounted) showSnack(context, 'Could not update your photo. Try again.');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _save(List<String> skills, bool looking) async {
    try {
      await _repo.saveProfile(_uid, skills: skills, lookingForTeam: looking);
    } catch (_) {
      if (mounted) showSnack(context, 'Could not save. Check your internet.');
    }
  }

  Future<void> _saveCerts(List<Cert> certs) async {
    try {
      await _repo.saveCertificates(_uid, certs);
    } catch (_) {
      if (mounted) showSnack(context, 'Could not save. Check your internet.');
    }
  }

  Future<void> _addCertificate(AppUser me) async {
    final title = TextEditingController();
    final link = TextEditingController();
    String? error;
    final result = await showDialog<Cert>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Add a certificate'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Title', hintText: 'e.g. Google UX Design, 2025'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: link,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: 'Verification link (optional)',
                  hintText: 'https://...',
                  errorText: error,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(80, 44)),
              onPressed: () {
                final t = title.text.trim();
                final l = link.text.trim();
                if (t.isEmpty) {
                  setLocal(() => error = 'Enter a title');
                } else if (l.isNotEmpty && !l.startsWith('http')) {
                  setLocal(() => error = 'Link must start with https://');
                } else {
                  Navigator.pop(ctx, Cert(title: t, link: l));
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    if (result != null) await _saveCerts([...me.certificates, result]);
  }

  Widget _section(String title, Widget child, {Widget? action}) => Padding(
    padding: const EdgeInsets.only(top: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [Expanded(child: Text(title, style: AppText.title)), if (action != null) action]),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: _stream,
      builder: (context, snap) {
        final me = snap.data;
        if (me == null) return const Center(child: CircularProgressIndicator());
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            const BrandBar(),
            const SizedBox(height: 18),
            const Text('Profile', style: AppText.big),
            const SizedBox(height: 18),
            AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: _uploading ? null : _changePhoto,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Avatar(me.name, size: 68, photoUrl: me.photoUrl),
                        if (_uploading)
                          const SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white)),
                        if (!_uploading)
                          const Positioned(
                            right: 0,
                            bottom: 0,
                            child: CircleAvatar(
                                radius: 11,
                                backgroundColor: AppColors.yellow,
                                child: Icon(Icons.camera_alt, size: 13, color: AppColors.ink)),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(me.name, style: AppText.title),
                        if (me.headline.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(me.headline, style: AppText.muted),
                        ],
                        const SizedBox(height: 8),
                        Pill(me.isMentor ? 'Mentor' : 'Builder'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => EditProfileScreen(me: me))),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit profile and contact details'),
            ),
            _section(
              'About',
              Text(
                me.bio.isEmpty ? 'Add a short bio so founders know who you are.' : me.bio,
                style: me.bio.isEmpty ? AppText.muted : const TextStyle(fontSize: 14, height: 1.4),
              ),
            ),
            _section(
              'Portfolio',
              me.portfolioUrl.isEmpty
                  ? const Text('Add a link to your GitHub, Behance or website.', style: AppText.muted)
                  : InkWell(
                onTap: () => openLink(context, me.portfolioUrl),
                child: Row(children: [
                  const Icon(Icons.link, color: AppColors.green),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(me.portfolioUrl,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.w600)),
                  ),
                ]),
              ),
            ),
            _section(
              'Certificates',
              me.certificates.isEmpty
                  ? const Text('Add courses or awards. A link lets founders verify them.', style: AppText.muted)
                  : Column(
                children: [
                  for (final c in me.certificates)
                    Row(children: [
                      const Icon(Icons.workspace_premium_outlined, color: AppColors.green),
                      const SizedBox(width: 8),
                      Expanded(child: Text(c.title, style: AppText.bold)),
                      if (c.link.isNotEmpty)
                        IconButton(
                          tooltip: 'Open verification link',
                          icon: const Icon(Icons.open_in_new, size: 20),
                          onPressed: () => openLink(context, c.link),
                        ),
                      IconButton(
                        tooltip: 'Remove',
                        icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.red),
                        onPressed: () => _saveCerts(me.certificates.where((x) => x != c).toList()),
                      ),
                    ]),
                ],
              ),
              action: TextButton.icon(
                onPressed: () => _addCertificate(me),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add'),
              ),
            ),
            if (!me.isMentor) ...[
              _section(
                'My skills',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Tap to add or remove. Founders see these.', style: AppText.muted),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final s in kSkills)
                          GestureDetector(
                            onTap: () {
                              final next = [...me.skills];
                              next.contains(s) ? next.remove(s) : next.add(s);
                              _save(next, me.lookingForTeam);
                            },
                            child: Pill(s, selected: me.skills.contains(s)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppColors.green,
                      title: const Text('I am looking for a team', style: AppText.bold),
                      subtitle: const Text('Shows you under "People looking for ideas".', style: AppText.muted),
                      value: me.lookingForTeam,
                      onChanged: (v) => _save(me.skills, v),
                    ),
                  ],
                ),
              ),
            ],
            _section(
              'Settings',
              AppCard(
                child: Column(
                  children: [
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.language),
                      title: Text('Language'),
                      subtitle: Text('English (Kinyarwanda coming soon)'),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.info_outline),
                      title: const Text('About Startup Team Builder'),
                      onTap: () => showAboutDialog(
                        context: context,
                        applicationName: 'Startup Team Builder',
                        applicationVersion: '1.0.0',
                        children: const [Text('Match student skills with ideas that need a team.')],
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.logout, color: AppColors.red),
                      title: const Text('Sign out', style: TextStyle(color: AppColors.red)),
                      onTap: () => context.read<AuthState>().signOut(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}