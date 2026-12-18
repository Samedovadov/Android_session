import 'package:flutter/material.dart';

import '../../data/demo_jobs.dart';
import 'job_details_screen.dart';

String? jobIdFromLink(String value) {
  final uri = Uri.tryParse(value);
  if (uri == null ||
      ((uri.hasScheme || uri.hasAuthority) &&
          (uri.scheme != 'narxoz' || uri.host != 'store'))) {
    return null;
  }
  final parts = uri.pathSegments;
  if (parts.length != 2 || parts.first != 'product' || parts.last.isEmpty) {
    return null;
  }
  return parts.last;
}

class LinkedJobScreen extends StatelessWidget {
  const LinkedJobScreen({super.key, required this.jobId});
  final String jobId;

  @override
  Widget build(BuildContext context) {
    for (final job in demoJobs) {
      if (job.id == jobId) return JobDetailsScreen(job: job);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Заказ по ссылке')),
      body: const Center(child: Text('Заказ не найден')),
    );
  }
}
