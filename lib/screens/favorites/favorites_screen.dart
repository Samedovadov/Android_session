import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/job_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final jobs = context.watch<AppState>().favorites;
    if (jobs.isEmpty) {
      return const EmptyState(
        icon: Icons.bookmark_border,
        title: 'Пока нет сохранённых заказов',
        description: 'Добавьте заказ в избранное из каталога или его деталей.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: jobs.length,
      itemBuilder: (_, index) => JobCard(job: jobs[index]),
    );
  }
}
