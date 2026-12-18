import 'dart:convert';

import '../models/job.dart';

const jobsJson = """
[
  {
    "id": "1",
    "title": "Мобильное приложение для кофейни",
    "client": "Coffee Lab",
    "budget": 180000,
    "category": "Разработка",
    "description": "Нужно разработать каталог напитков и экран программы лояльности. Есть готовый дизайн. Результат: адаптивное Flutter-приложение и исходный код.",
    "skills": ["Flutter", "Dart", "REST API"]
  },
  {
    "id": "2",
    "title": "Дизайн сайта студии архитектуры",
    "client": "Forma Studio",
    "budget": 95000.50,
    "category": "Дизайн",
    "description": "Создать дизайн главной страницы и портфолио проектов. Подготовить мобильную версию и компоненты в Figma.",
    "skills": ["Figma", "UI/UX"]
  },
  {
    "id": "3",
    "title": "Тексты для образовательной платформы",
    "client": "Study Space",
    "budget": 45000,
    "category": "Тексты",
    "description": "Подготовить описания десяти курсов и приветственное письмо. Стиль — простой и понятный. Примеры и материалы предоставим.",
    "skills": ["Копирайтинг", "Редактура"]
  }
]
""";

final List<Job> demoJobs = List.unmodifiable(
  (jsonDecode(jobsJson) as List<dynamic>).map(
    (item) => Job.fromJson(item as Map<String, dynamic>),
  ),
);
