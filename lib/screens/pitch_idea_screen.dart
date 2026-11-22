import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/idea.dart';
import '../repositories/app_repository.dart';
import '../services/cloudinary_service.dart';
import '../state/auth_state.dart';
import '../theme/app_theme.dart';
import '../utils.dart';
import '../widgets/common.dart';

class PitchIdeaScreen extends StatefulWidget {
  const PitchIdeaScreen({super.key});

  @override
  State<PitchIdeaScreen> createState() => _PitchIdeaScreenState();
}

class _RoleDraft {
  String title;
  int seats;
  _RoleDraft(this.title, this.seats);
}

class _PitchIdeaScreenState extends State<PitchIdeaScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _problem = TextEditingController();
  final _solution = TextEditingController();
  String? _sector;
  final List<_RoleDraft> _roles = [_RoleDraft('Developer', 1)];
  bool _busy = false;
  XFile? _image;
  Uint8List? _preview;

  Future<void> _pickImage() async {
    final file = await context.read<CloudinaryService>().pick();
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (mounted) setState(() {
      _image = file;
      _preview = bytes;
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _problem.dispose();
    _solution.dispose();
    super.dispose();
  }

  String? _min(String? v, int n, String what) =>
      (v == null || v.trim().length < n) ? '$what must be at least $n characters.' : null;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final titles = _roles.map((r) => r.title).toList();
    if (titles.toSet().length != titles.length) {
      showSnack(context, 'Each role can only appear once. Add seats instead.');
      return;
    }
    setState(() => _busy = true);
    try {
      String imageUrl = '';
      if (_image != null) {
        imageUrl = await context.read<CloudinaryService>().upload(_image!);
      }
      if (!mounted) return;
      await context.read<AppRepository>().createIdea(
            user: context.read<AuthState>().user!,
            title: _title.text.trim(),
            problem: _problem.text.trim(),
            solution: _solution.text.trim(),
            sector: _sector!,
            roles: [for (final r in _roles) Role(title: r.title, seats: r.seats, filled: 0)],
            imageUrl: imageUrl,
          );
      if (!mounted) return;
      Navigator.pop(context);
      showSnack(context, 'Your idea is live.');
    } on UploadFailure catch (e) {
      if (mounted) showSnack(context, e.message);
    } catch (_) {
      if (mounted) showSnack(context, 'Could not save your idea. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            const Text('Pitch your idea', style: AppText.big),
            const SizedBox(height: 18),
            GestureDetector(
              onTap: _busy ? null : _pickImage,
              child: Container(
                height: 150,
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(14),
                  image: _preview == null ? null : DecorationImage(image: MemoryImage(_preview!), fit: BoxFit.cover),
                ),
                child: _preview == null
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_photo_alternate_outlined, color: AppColors.green, size: 32),
                            SizedBox(height: 6),
                            Text('Add a cover photo (optional)', style: AppText.bold),
                          ],
                        ),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Idea name'),
              validator: (v) => _min(v, 3, 'Name'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _problem,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'The problem', alignLabelWithHint: true),
              validator: (v) => _min(v, 20, 'Problem'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _solution,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'The solution', alignLabelWithHint: true),
              validator: (v) => _min(v, 20, 'Solution'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _sector,
              decoration: const InputDecoration(labelText: 'Where is the problem? (sector)'),
              items: [for (final s in kSectors) DropdownMenuItem(value: s, child: Text(s))],
              onChanged: (v) => setState(() => _sector = v),
              validator: (v) => v == null ? 'Choose a sector.' : null,
            ),
            const SizedBox(height: 22),
            const Text('Roles you need', style: AppText.title),
            const SizedBox(height: 8),
            for (var i = 0; i < _roles.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _roles[i].title,
                        decoration: const InputDecoration(isDense: true),
                        items: [for (final t in kRoleTitles) DropdownMenuItem(value: t, child: Text(t))],
                        onChanged: (v) => setState(() => _roles[i].title = v!),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: _roles[i].seats > 1 ? () => setState(() => _roles[i].seats--) : null,
                    ),
                    Text('${_roles[i].seats}', style: AppText.title),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: _roles[i].seats < 5 ? () => setState(() => _roles[i].seats++) : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppColors.red),
                      onPressed: _roles.length > 1 ? () => setState(() => _roles.removeAt(i)) : null,
                    ),
                  ],
                ),
              ),
            TextButton.icon(
              onPressed: _roles.length < kRoleTitles.length
                  ? () => setState(() {
                        final unused = kRoleTitles.firstWhere(
                          (t) => !_roles.any((r) => r.title == t),
                          orElse: () => kRoleTitles.first,
                        );
                        _roles.add(_RoleDraft(unused, 1));
                      })
                  : null,
              icon: const Icon(Icons.add),
              label: const Text('Add another role'),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : const Text('Publish idea'),
            ),
          ],
        ),
      ),
    );
  }
}
