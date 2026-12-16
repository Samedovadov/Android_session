import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: const [
      ListTile(
        leading: Icon(Icons.info_outline),
        title: Text('Freelance Finder'),
        subtitle: Text(
          'Поиск фриланс-проектов и сохранение интересных заказов.',
        ),
      ),
      ListTile(
        leading: Icon(Icons.palette_outlined),
        title: Text('Оформление'),
        subtitle: Text(
          'Сохранение и выбор темы появятся на этапе локального хранения.',
        ),
      ),
    ],
  );
}
