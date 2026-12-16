import 'package:flutter/material.dart';

import '../models/job.dart';
import '../services/job_api.dart';
import '../widgets/empty_state.dart';
import '../widgets/job_card.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key, this.api});
  final JobApi? api;

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  late final JobApi _api = widget.api ?? JobApi();
  late Future<List<Job>> _jobs = _api.fetchJobs();

  Future<void> _reload() async {
    final next = _api.fetchJobs();
    setState(() {
      _jobs = next;
    });
    try {
      await next;
    } catch (_) {
      // FutureBuilder presents the error and retry action.
    }
  }

  @override
  void dispose() {
    if (widget.api == null) _api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Job>>(
    future: _jobs,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off, size: 48),
                const SizedBox(height: 16),
                Text(snapshot.error.toString(), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _reload,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Повторить'),
                ),
              ],
            ),
          ),
        );
      }
      final jobs = snapshot.data!;
      return RefreshIndicator(
        onRefresh: _reload,
        child: jobs.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 80),
                  EmptyState(
                    icon: Icons.work_outline,
                    title: 'Заказов пока нет',
                    description: 'Потяните вниз, чтобы обновить список.',
                  ),
                ],
              )
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Найдите свой следующий проект',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  const Text('Учебные заказы • суммы в тенге'),
                  const SizedBox(height: 16),
                  ...jobs.map(
                    (job) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: JobCard(job: job),
                    ),
                  ),
                ],
              ),
      );
    },
  );
}
