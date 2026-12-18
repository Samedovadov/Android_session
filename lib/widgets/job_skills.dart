import 'package:flutter/material.dart';

class JobSkills extends StatelessWidget {
  const JobSkills({super.key, required this.skills});
  final List<String> skills;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: skills.map((skill) => Chip(label: Text(skill))).toList(),
    );
  }
}
