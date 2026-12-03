import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/idea.dart';
import '../repositories/app_repository.dart';
import '../utils.dart';
import '../widgets/common.dart';

import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import '../services/cloudinary_service.dart';

class EditIdeaScreen extends StatefulWidget {
  final Idea idea;
  const EditIdeaScreen({super.key, required this.idea});

  @override
  State<EditIdeaScreen> createState() => _EditIdeaScreenState();
}

class _EditIdeaScreenState extends State<EditIdeaScreen> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.idea.title);
  late final _problem = TextEditingController(text: widget.idea.problem);
  late final _solution = TextEditingController(text: widget.idea.solution);
  late String? _sector =
  kSectors.contains(widget.idea.sector) ? widget.idea.sector : null;
  bool _busy = false;

  XFile? _image;
  Uint8List? _preview;

  @override
  void dispose() {
    _title.dispose();
    _problem.dispose();
    _solution.dispose();
    super.dispose();
  }

  String? _min(String? v, int n, String what) =>
      (v == null || v.trim().length < n)
          ? '$what must be at least $n characters.'
          : null;

  Future<void> _pickImage() async {
    final file = await context.read<CloudinaryService>().pick();
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _image = file;
      _preview = bytes;
    });
  }
  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      String? imageUrl;
      if (_image != null) {
        imageUrl = await context.read<CloudinaryService>().upload(_image!);
      }
      await context.read<AppRepository>().updateIdea(
        widget.idea.id,
        title: _title.text.trim(),
        problem: _problem.text.trim(),
        solution: _solution.text.trim(),
        sector: _sector!,
        imageUrl: imageUrl,
      );
      if (!mounted) return;
      Navigator.pop(context);
      showSnack(context, 'Idea updated.');
    } on UploadFailure catch (e) {
      if (mounted) showSnack(context, e.message);
    } catch (_) {
      if (mounted) showSnack(context, 'Could not save. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit idea')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            InkWell(
              onTap: _busy ? null : _pickImage,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3EEE6),
                  borderRadius: BorderRadius.circular(16),
                  image: _preview != null
                      ? DecorationImage(image: MemoryImage(_preview!), fit: BoxFit.cover)
                      : (widget.idea.imageUrl.isNotEmpty
                      ? DecorationImage(
                      image: NetworkImage(widget.idea.imageUrl),
                      fit: BoxFit.cover)
                      : null),
                ),
                child: const Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: Chip(
                      avatar: Icon(Icons.edit, size: 16),
                      label: Text('Change photo'),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Idea name'),
              validator: (v) => _min(v, 3, 'Name'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _problem,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'The problem', alignLabelWithHint: true),
              validator: (v) => _min(v, 20, 'Problem'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _solution,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'The solution', alignLabelWithHint: true),
              validator: (v) => _min(v, 20, 'Solution'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _sector,
              decoration: const InputDecoration(labelText: 'Sector'),
              items: [
                for (final s in kSectors)
                  DropdownMenuItem(value: s, child: Text(s))
              ],
              onChanged: (v) => setState(() => _sector = v),
              validator: (v) => v == null ? 'Choose a sector.' : null,
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white))
                  : const Text('Save changes'),
            ),
          ],
        ),
      ),
    );
  }
}