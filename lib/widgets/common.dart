import 'package:flutter/material.dart';

import '../models/idea.dart';
import '../theme/app_theme.dart';

/// Shows a live list from Firestore with loading, error and empty states.
/// The stream is created once, so the list does not flicker on rebuilds.
class StreamView<T> extends StatefulWidget {
  final Stream<List<T>> Function() create;
  final Widget Function(BuildContext, List<T>) builder;
  final String emptyText;
  const StreamView({
    super.key,
    required this.create,
    required this.builder,
    this.emptyText = 'Nothing here yet.',
  });

  @override
  State<StreamView<T>> createState() => _StreamViewState<T>();
}

class _StreamViewState<T> extends State<StreamView<T>> {
  late  Stream<List<T>> _stream = widget.create();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<T>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Message(
                icon: Icons.wifi_off,
                text: 'Could not load. Check your internet and try again.',
              ),
              OutlinedButton(
                onPressed: () => setState(() => _stream = widget.create()),
                child: const Text('Retry'),
              ),
            ],
          );
        }
        if (!snap.hasData) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snap.data!.isEmpty) {
          return Message(icon: Icons.inbox_outlined, text: widget.emptyText);
        }
        return widget.builder(context, snap.data!);
      },
    );
  }
}

class Message extends StatelessWidget {
  final IconData icon;
  final String text;
  const Message({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: AppColors.fieldBorder),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: AppText.muted),
          ],
        ),
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  const AppCard({super.key, required this.child, this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Material(
      color: color ?? Colors.white,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: AppColors.line),
          ),
          child: child,
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final bool selected;
  final Color? color;
  const Pill(this.text, {super.key, this.selected = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: color ?? (selected ? AppColors.green : AppColors.mint),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : AppColors.green,
        ),
      ),
    );
  }
}

class Avatar extends StatelessWidget {
  final String name;
  final double size;
  final String photoUrl;
  const Avatar(this.name, {super.key, this.size = 40, this.photoUrl = ''});

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoUrl.isNotEmpty;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.green,
      backgroundImage: hasPhoto ? NetworkImage(photoUrl) : null,
      child: hasPhoto
          ? null
          : Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: size * 0.38),
            ),
    );
  }
}

/// A rounded picture from a link, hidden quietly if it cannot load.
class CoverImage extends StatelessWidget {
  final String url;
  final double height;
  const CoverImage(this.url, {super.key, this.height = 160});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        url,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        loadingBuilder: (c, child, p) => p == null
            ? child
            : SizedBox(height: height, child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
      ),
    );
  }
}

/// Green dot = seat taken, yellow dot = seat open.
class SeatDots extends StatelessWidget {
  final Role role;
  const SeatDots({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < role.seats; i++)
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < role.filled ? AppColors.green : AppColors.yellow,
              border: Border.all(color: i < role.filled ? AppColors.green : const Color(0xFFE0B800), width: 2),
            ),
          ),
      ],
    );
  }
}

void showSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
