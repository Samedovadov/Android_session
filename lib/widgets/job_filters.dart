import 'package:flutter/material.dart';

class JobFilters extends StatelessWidget {
  const JobFilters({
    super.key,
    required this.controller,
    required this.categories,
    required this.selectedCategory,
    required this.resultCount,
    required this.onSearchChanged,
    required this.onCategoryChanged,
  });

  final TextEditingController controller;
  final List<String> categories;
  final String? selectedCategory;
  final int resultCount;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String?> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Найдите свой следующий проект',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Разработка, дизайн и тексты — выберите свой проект.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        TextField(
          controller: controller,
          onChanged: onSearchChanged,
          decoration: const InputDecoration(
            labelText: 'Поиск заказов',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ChoiceChip(
              label: const Text('Все'),
              selected: selectedCategory == null,
              onSelected: (_) => onCategoryChanged(null),
            ),
            ...categories.map((category) {
              return ChoiceChip(
                label: Text(category),
                selected: category == selectedCategory,
                onSelected: (_) => onCategoryChanged(category),
              );
            }),
          ],
        ),
        const SizedBox(height: 16),
        Text('Найдено: $resultCount'),
        const SizedBox(height: 12),
      ],
    );
  }
}
