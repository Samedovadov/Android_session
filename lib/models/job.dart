class Job {
  const Job({
    required this.id,
    required this.title,
    required this.client,
    required this.budget,
    required this.category,
    required this.description,
    required this.skills,
  });

  final String id;
  final String title;
  final String client;
  final double budget;
  final String category;
  final String description;
  final List<String> skills;

  factory Job.fromJson(Map<String, dynamic> json) => Job(
    id: json['id'] as String,
    title: json['title'] as String,
    client: json['client'] as String,
    budget: (json['budget'] as num).toDouble(),
    category: json['category'] as String,
    description: json['description'] as String,
    skills: List<String>.unmodifiable((json['skills'] as List).cast<String>()),
  );
}
