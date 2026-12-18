import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _saving = false;

  Future<void> _save(Future<void> Function() action) async {
    setState(() => _saving = true);
    try {
      await action();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Сохранено')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось сохранить изменения')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _editName() async {
    final state = context.read<AppState>();
    String editedName = state.name;
    final formKey = GlobalKey<FormState>();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Имя пользователя'),
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: state.name,
            onChanged: (value) => editedName = value,
            autofocus: true,
            maxLength: 40,
            decoration: const InputDecoration(labelText: 'Ваше имя'),
            validator: (value) =>
                value == null || value.trim().isEmpty ? 'Введите имя' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, editedName.trim());
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    if (name != null && mounted) await _save(() => state.setName(name));
  }

  Future<void> _clearFavorites() async {
    final state = context.read<AppState>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Очистить избранное?'),
        content: const Text(
          'Все сохранённые заказы будут удалены из избранного.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Очистить'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) await _save(state.clearFavorites);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Профиль', style: Theme.of(context).textTheme.titleLarge),
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(state.name),
          subtitle: const Text('Имя пользователя'),
          trailing: const Icon(Icons.edit_outlined),
          onTap: _saving ? null : _editName,
        ),
        const Divider(),
        SwitchListTile(
          title: const Text('Тёмная тема'),
          subtitle: const Text('Сохраняется после перезапуска'),
          value: state.dark,
          onChanged: _saving
              ? null
              : (value) => _save(() => state.setDark(value)),
        ),
        ListTile(
          leading: const Icon(Icons.delete_outline),
          title: const Text('Очистить избранное'),
          subtitle: Text('Сохранено заказов: ${state.favorites.length}'),
          onTap: _saving || state.favorites.isEmpty ? null : _clearFavorites,
        ),
        const Divider(),
        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('Freelance Finder'),
          subtitle: Text(
            'Учебный каталог. Избранное и отклики сохраняются на устройстве.',
          ),
        ),
      ],
    );
  }
}
