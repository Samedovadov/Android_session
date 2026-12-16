import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/job.dart';

class JobApiException implements Exception {
  const JobApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class JobApi {
  JobApi({http.Client? client, Uri? endpoint})
    : _client = client ?? http.Client(),
      endpoint =
          endpoint ??
          Uri.parse(
            const String.fromEnvironment(
              'JOBS_API_URL',
              defaultValue: 'http://127.0.0.1:8080/jobs',
            ),
          );

  final http.Client _client;
  final Uri endpoint;

  Future<List<Job>> fetchJobs() async {
    try {
      final response = await _client
          .get(endpoint)
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw const JobApiException('Сервер недоступен. Попробуйте ещё раз.');
      }
      final decoded =
          jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
      return List<Job>.unmodifiable(
        decoded.map((item) => Job.fromJson(item as Map<String, dynamic>)),
      );
    } on JobApiException {
      rethrow;
    } catch (_) {
      throw const JobApiException(
        'Не удалось загрузить заказы. Проверьте подключение и повторите попытку.',
      );
    }
  }

  void close() => _client.close();
}
