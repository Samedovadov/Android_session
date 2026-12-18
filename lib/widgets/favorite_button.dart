import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/job.dart';
import '../providers/app_state.dart';

class FavoriteButton extends StatefulWidget {
  const FavoriteButton({super.key, required this.job});
  final Job job;
  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  bool _saving = false;
  Future<void> _toggle() async {
    setState(() => _saving = true);
    try {
      await context.read<AppState>().toggleFavorite(widget.job);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Не удалось сохранить. Повторите попытку.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<AppState>().isFavorite(widget.job.id);
    return IconButton(
      tooltip: saved ? 'Удалить из избранного' : 'В избранное',
      onPressed: _saving ? null : _toggle,
      icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
    );
  }
}
