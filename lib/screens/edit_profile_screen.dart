import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../repositories/app_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class EditProfileScreen extends StatefulWidget {
  final AppUser me;
  const EditProfileScreen({super.key, required this.me});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final _headline = TextEditingController(text: widget.me.headline);
  late final _bio = TextEditingController(text: widget.me.bio);
  late final _portfolio = TextEditingController(text: widget.me.portfolioUrl);
  final _phone = TextEditingController();
  final _email = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    context.read<AppRepository>().getContact(widget.me.uid).then((c) {
      if (!mounted) return;
      _phone.text = c['phone'] ?? '';
      _email.text = c['email'] ?? '';
    });
  }

  @override
  void dispose() {
    for (final c in [_headline, _bio, _portfolio, _phone, _email]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _link(String? v) {
    final s = (v ?? '').trim();
    return s.isEmpty || s.startsWith('http://') || s.startsWith('https://')
        ? null
        : 'Start with https://';
  }

  String? _phoneOk(String? v) {
    final s = (v ?? '').trim();
    return s.isEmpty || RegExp(r'^\+?[0-9 ]{9,16}$').hasMatch(s) ? null : 'Enter a valid phone number';
  }

  String? _emailOk(String? v) {
    final s = (v ?? '').trim();
    return s.isEmpty || RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s) ? null : 'Enter a valid email';
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final repo = context.read<AppRepository>();
    try {
      await repo.saveDetails(widget.me.uid,
          headline: _headline.text.trim(),
          bio: _bio.text.trim(),
          portfolioUrl: _portfolio.text.trim());
      await repo.saveContact(widget.me.uid, phone: _phone.text.trim(), email: _email.text.trim());
      if (!mounted) return;
      Navigator.pop(context);
      showSnack(context, 'Profile saved.');
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        showSnack(context, 'Could not save. Check your internet.');
      }
    }
  }

  Widget _label(String t) =>
      Padding(padding: const EdgeInsets.only(bottom: 6, top: 16), child: Text(t, style: AppText.bold));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          children: [
            _label('Headline'),
            TextFormField(
              controller: _headline,
              maxLength: 60,
              decoration: const InputDecoration(hintText: 'e.g. Flutter developer, Year 3 IT'),
            ),
            _label('About you'),
            TextFormField(
              controller: _bio,
              maxLength: 300,
              maxLines: 4,
              decoration: const InputDecoration(hintText: 'What you have built, what you want to learn'),
            ),
            _label('Portfolio link'),
            TextFormField(
              controller: _portfolio,
              keyboardType: TextInputType.url,
              validator: _link,
              decoration: const InputDecoration(hintText: 'https://github.com/you or your site'),
            ),
            const Divider(height: 36),
            const Text('Contact details (private)', style: AppText.title),
            const SizedBox(height: 4),
            const Text(
              'Only you can read these. They are shared with a founder only when you apply to their idea.',
              style: AppText.muted,
            ),
            _label('Phone / WhatsApp'),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              validator: _phoneOk,
              decoration: const InputDecoration(hintText: '+250 7XX XXX XXX'),
            ),
            _label('Contact email'),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: _emailOk,
              decoration: const InputDecoration(hintText: 'name@example.com'),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}