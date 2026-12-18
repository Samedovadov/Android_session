import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/job.dart';
import '../providers/app_state.dart';
import '../screens/applications/application_form_screen.dart';

class ApplicationButton extends StatelessWidget {
  const ApplicationButton({super.key, required this.job});
  final Job job;

  Future<void> _openForm(BuildContext context) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(builder: (_) => ApplicationFormScreen(job: job)),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Предложение сохранено во вкладке «Отклики»'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final application = context.watch<AppState>().applicationFor(job.id);
    var buttonText = 'Откликнуться';
    if (application != null) {
      buttonText = application.withdrawn
          ? 'Подготовить снова'
          : 'Редактировать отклик';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (application != null) ...[
          Text('Статус отклика: ${application.status}'),
          const SizedBox(height: 8),
        ],
        FilledButton.icon(
          onPressed: () => _openForm(context),
          icon: const Icon(Icons.edit_note),
          label: Text(buttonText),
        ),
      ],
    );
  }
}
