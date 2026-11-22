import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/idea.dart';
import '../repositories/app_repository.dart';
import '../state/auth_state.dart';
import '../theme/app_theme.dart';
import '../utils.dart';
import '../widgets/common.dart';

class ApplyScreen extends StatefulWidget {
  final Idea idea;
  final Role role;
  const ApplyScreen({super.key, required this.idea, required this.role});

  @override
  State<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends State<ApplyScreen> {
  static const _minChars = 40;
  static const _hourOptions = {'2 to 4': 3, '5 to 8': 6, '9 or more': 10};

  final _message = TextEditingController();
  final _skills = <String>{};
  int _hours = 6;
  bool _touched = false;
  bool _busy = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  String? get _messageError {
    if (!_touched) return null;
    final n = _message.text.trim().length;
    return n < _minChars ? 'Write at least $_minChars characters about what you can do.' : null;
  }

  bool get _valid => _message.text.trim().length >= _minChars && _skills.isNotEmpty;

  Future<void> _submit() async {
    setState(() => _touched = true);
    if (!_valid) return;
    setState(() => _busy = true);
    try {
      await context.read<AppRepository>().apply(
            idea: widget.idea,
            user: context.read<AuthState>().user!,
            roleTitle: widget.role.title,
            skills: _skills.toList(),
            message: _message.text.trim(),
            hours: _hours,
          );
      if (!mounted) return;
      Navigator.pop(context);
      showSnack(context, 'Application sent to ${widget.idea.founderName}.');
    } on AppFailure catch (e) {
      if (mounted) showSnack(context, e.message);
    } catch (_) {
      if (mounted) showSnack(context, 'Could not send. Check your internet and try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final n = _message.text.trim().length;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text('Apply as ${widget.role.title}', style: AppText.big),
          const SizedBox(height: 6),
          Text('${widget.idea.title}, ${widget.role.seats - widget.role.filled} seat(s) left', style: AppText.muted),
          const SizedBox(height: 22),
          const Text('Your skills', style: AppText.bold),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in kSkills)
                GestureDetector(
                  onTap: () => setState(() => _skills.contains(s) ? _skills.remove(s) : _skills.add(s)),
                  child: Pill(s, selected: _skills.contains(s)),
                ),
            ],
          ),
          if (_touched && _skills.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text('Pick at least one skill.', style: TextStyle(color: AppColors.red, fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          const SizedBox(height: 20),
          const Text('Why you?', style: AppText.bold),
          const SizedBox(height: 8),
          TextField(
            controller: _message,
            maxLines: 4,
            maxLength: 300,
            onChanged: (_) => setState(() => _touched = true),
            decoration: InputDecoration(
              hintText: 'Tell the founder what you can build or do for this team.',
              errorText: _messageError,
              counterText: '$n/$_minChars',
            ),
          ),
          const SizedBox(height: 12),
          const Text('Hours per week', style: AppText.bold),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final e in _hourOptions.entries)
                GestureDetector(
                  onTap: () => setState(() => _hours = e.value),
                  child: Pill(e.key, selected: _hours == e.value),
                ),
            ],
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                : const Text('Send application'),
          ),
        ],
      ),
    );
  }
}
