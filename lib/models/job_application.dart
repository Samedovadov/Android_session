import 'job.dart';

class JobApplication {
  const JobApplication({
    required this.job,
    required this.message,
    required this.price,
    this.days = 7,
    this.withdrawn = false,
  });

  final Job job;
  final String message;
  final double price;
  final int days;
  final bool withdrawn;
  String get status => withdrawn ? 'Отозван' : 'Подготовлен';
  String get priceLabel =>
      '${price.toStringAsFixed(price == price.roundToDouble() ? 0 : 2)} ₸';

  Map<String, dynamic> toJson() => {
    'job': job.toJson(),
    'message': message,
    'price': price,
    'days': days,
    'withdrawn': withdrawn,
  };

  factory JobApplication.fromJson(Map<String, dynamic> json) {
    final job = Job.fromJson(json['job'] as Map<String, dynamic>);
    return JobApplication(
      job: job,
      message: json['message'] as String,
      price: (json['price'] as num?)?.toDouble() ?? job.budget,
      days: json['days'] as int? ?? 7,
      withdrawn: json['withdrawn'] as bool? ?? false,
    );
  }
}
