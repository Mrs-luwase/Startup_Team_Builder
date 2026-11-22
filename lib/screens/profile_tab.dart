import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../repositories/app_repository.dart';
import '../services/cloudinary_service.dart';
import '../state/auth_state.dart';
import '../theme/app_theme.dart';
import '../utils.dart';
import '../widgets/common.dart';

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

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: _stream,
      builder: (context, snap) {
        final me = snap.data;
        if (me == null) return const Center(child: CircularProgressIndicator());
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Profile', style: AppText.big),
            const SizedBox(height: 18),
            Row(
              children: [
                GestureDetector(
                  onTap: _uploading ? null : _changePhoto,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Avatar(me.name, size: 64, photoUrl: me.photoUrl),
                      if (_uploading)
                        const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white)),
                      if (!_uploading)
                        const Positioned(
                          right: 0,
                          bottom: 0,
                          child: CircleAvatar(radius: 11, backgroundColor: AppColors.yellow, child: Icon(Icons.camera_alt, size: 13, color: AppColors.ink)),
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
                      const SizedBox(height: 4),
                      Pill(me.isMentor ? 'Mentor' : 'Builder'),
                    ],
                  ),
                ),
              ],
            ),
            if (!me.isMentor) ...[
              const SizedBox(height: 24),
              const Text('My skills', style: AppText.bold),
              const SizedBox(height: 4),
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
              const SizedBox(height: 18),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.green,
                title: const Text('I am looking for a team', style: AppText.bold),
                subtitle: const Text('Shows you under "People looking for ideas".', style: AppText.muted),
                value: me.lookingForTeam,
                onChanged: (v) => _save(me.skills, v),
              ),
            ],
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => context.read<AuthState>().signOut(),
              icon: const Icon(Icons.logout),
              label: const Text('Sign out'),
            ),
          ],
        );
      },
    );
  }
}
