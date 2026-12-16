import 'package:flutter/material.dart';

import '../widgets/empty_state.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) => const EmptyState(
    icon: Icons.bookmark_border,
    title: 'Пока нет сохранённых заказов',
    description: 'Здесь будут проекты, которые вы добавите в избранное.',
  );
}
