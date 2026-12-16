import 'dart:convert';
import 'dart:io';

// Run from the project root: dart run server/server.dart
Future<void> main() async {
  final jobs = await File('server/jobs.json').readAsString();
  // Validate the fixture at startup rather than failing during a request.
  jsonDecode(jobs.replaceFirst('\uFEFF', ''));
  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  stdout.writeln('Freelance API listening on port $port');
  await for (final request in server) {
    request.response.headers
      ..set('Access-Control-Allow-Origin', '*')
      ..set('Access-Control-Allow-Methods', 'GET, OPTIONS')
      ..contentType = ContentType.json;
    if (request.method == 'OPTIONS') {
      request.response.statusCode = HttpStatus.noContent;
    } else if (request.method != 'GET') {
      request.response.statusCode = HttpStatus.methodNotAllowed;
      request.response.write(jsonEncode({'error': 'Method not allowed'}));
    } else if (request.uri.path == '/jobs') {
      request.response.write(jobs.replaceFirst('\uFEFF', ''));
    } else if (request.uri.path == '/health') {
      request.response.write(jsonEncode({'status': 'ok'}));
    } else {
      request.response.statusCode = HttpStatus.notFound;
      request.response.write(jsonEncode({'error': 'Not found'}));
    }
    await request.response.close();
  }
}
