import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_state.dart';
import '../../widgets/application_button.dart';
import '../../widgets/empty_state.dart';
import '../jobs/job_details_screen.dart';

class ApplicationsScreen extends StatelessWidget {
  const ApplicationsScreen({super.key});

  Future<void> _withdraw(BuildContext context, String id) async {
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Отозвать предложение?'),
        content: const Text(
          'Текст, цена и срок сохранятся. Отклик можно подготовить снова.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Отозвать'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await state.withdrawApplication(id);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Не удалось отозвать отклик')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final applications = context.watch<AppState>().applications;
    if (applications.isEmpty) {
      return const EmptyState(
        icon: Icons.edit_note,
        title: 'Откликов пока нет',
        description: 'Откройте заказ и подготовьте своё предложение.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: applications.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text(
              'Локальные отклики: сообщения не отправлены заказчикам.',
            ),
          );
        }
        final application = applications[index - 1];
        final job = application.job;
        return Card(
          key: ValueKey(job.id),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(job.title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(job.client),
                const SizedBox(height: 12),
                Text(application.message),
                const SizedBox(height: 12),
                Text(
                  'Ваши условия: ${application.priceLabel} • ${application.days} дн.',
                ),
                const SizedBox(height: 16),
                ApplicationButton(job: job),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => JobDetailsScreen(job: job),
                        ),
                      ),
                      child: const Text('Открыть заказ'),
                    ),
                    if (!application.withdrawn)
                      TextButton(
                        onPressed: () => _withdraw(context, job.id),
                        child: const Text('Отозвать'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
