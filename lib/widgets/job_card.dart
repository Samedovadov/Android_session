import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/job.dart';
import '../providers/app_state.dart';
import '../screens/jobs/job_details_screen.dart';
import 'favorite_button.dart';
import 'job_icon.dart';
import 'job_skills.dart';

class JobCard extends StatelessWidget {
  const JobCard({super.key, required this.job});
  final Job job;

  void _openDetails(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => JobDetailsScreen(job: job)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final application = context.watch<AppState>().applicationFor(job.id);
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openDetails(context),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: JobIcon(id: job.id),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      job.category,
                      style: TextStyle(color: colors.primary),
                    ),
                  ),
                  FavoriteButton(job: job),
                ],
              ),
              const SizedBox(height: 8),
              Text(job.title, style: text.titleLarge),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.business_outlined, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(job.client)),
                ],
              ),
              const SizedBox(height: 16),
              JobSkills(skills: job.skills),
              const SizedBox(height: 16),
              Text('Бюджет', style: text.bodySmall),
              const SizedBox(height: 4),
              Text(job.budgetLabel, style: text.titleLarge),
              if (application != null) ...[
                const SizedBox(height: 12),
                Text(
                  'Ваш отклик: ${application.status}',
                  style: TextStyle(color: colors.primary),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
