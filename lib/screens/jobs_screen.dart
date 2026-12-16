import 'package:flutter/material.dart';

import '../data/demo_jobs.dart';
import '../widgets/job_card.dart';

class JobsScreen extends StatelessWidget {
  const JobsScreen({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Text(
        'Найдите свой следующий проект',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 8),
      const Text('Демонстрационный каталог • суммы в тенге'),
      const SizedBox(height: 16),
      ...demoJobs.map(
        (job) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: JobCard(job: job),
        ),
      ),
    ],
  );
}
