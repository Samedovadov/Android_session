import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/demo_jobs.dart';
import '../../models/job.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/job_card.dart';
import '../../widgets/job_filters.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  final _searchController = TextEditingController();
  String _searchText = '';
  String? _selectedCategory;
  Timer? _searchTimer;

  void _changeSearch(String value) {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _searchText = value.trim().toLowerCase());
    });
  }

  List<Job> _filterJobs() {
    return demoJobs.where((job) {
      final matchesCategory =
          _selectedCategory == null || job.category == _selectedCategory;
      final text = '${job.title} ${job.description} ${job.skills.join(' ')}';
      return matchesCategory && text.toLowerCase().contains(_searchText);
    }).toList();
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jobs = _filterJobs();
    final categories = demoJobs.map((job) => job.category).toSet().toList()
      ..sort();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: jobs.isEmpty ? 2 : jobs.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return JobFilters(
            controller: _searchController,
            categories: categories,
            selectedCategory: _selectedCategory,
            resultCount: jobs.length,
            onSearchChanged: _changeSearch,
            onCategoryChanged: (category) =>
                setState(() => _selectedCategory = category),
          );
        }
        if (jobs.isEmpty) {
          return const EmptyState(
            icon: Icons.search_off,
            title: 'Заказы не найдены',
            description: 'Измените поиск или категорию.',
          );
        }
        final job = jobs[index - 1];
        return Padding(
          key: ValueKey(job.id),
          padding: const EdgeInsets.only(bottom: 12),
          child: JobCard(job: job),
        );
      },
    );
  }
}
