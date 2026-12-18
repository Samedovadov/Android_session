import 'package:flutter/material.dart';

import '../../models/job.dart';
import '../../widgets/application_button.dart';
import '../../widgets/favorite_button.dart';
import '../../widgets/job_icon.dart';
import '../../widgets/job_skills.dart';

class JobDetailsScreen extends StatelessWidget {
  const JobDetailsScreen({super.key, required this.job});
  final Job job;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Детали заказа'),
      actions: [FavoriteButton(job: job)],
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: JobIcon(id: job.id),
              ),
              const SizedBox(height: 12),
              Text(
                job.category,
                style: TextStyle(color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(height: 12),
              Text(
                job.title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              Text(job.client),
              const SizedBox(height: 12),
              Text(
                job.budgetLabel,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 24),
              const Text('Описание проекта'),
              const SizedBox(height: 8),
              Text(job.description),
              const SizedBox(height: 24),
              JobSkills(skills: job.skills),
              const SizedBox(height: 24),
              ApplicationButton(job: job),
            ],
          ),
        ),
      ),
    ),
  );
}
