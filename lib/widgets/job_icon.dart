import 'package:flutter/material.dart';

class JobIcon extends StatelessWidget {
  const JobIcon({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'job-$id',
      child: Material(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
        child: const Padding(
          padding: EdgeInsets.all(12),
          child: Icon(Icons.work_outline, size: 28),
        ),
      ),
    );
  }
}
