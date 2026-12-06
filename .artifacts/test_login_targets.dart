import 'dart:convert';
import 'dart:io';

void main() async {
  final client = HttpClient()..connectionTimeout = Duration(seconds: 2);
  final targets = [
    'http://10.10.26.182:5002',
    'http://10.10.26.235:5002',
  ];

  for (final t in targets) {
    print('=== Target $t ===');
    try {
      final req = await client.postUrl(Uri.parse('$t/api/v1/auth/login'));
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode({'email': 'test@test.com', 'password': 'password123'}));
      final res = await req.close();
      print('Login Status: ${res.statusCode}');
      final body = await res.transform(utf8.decoder).join();
      print('Login Body: $body');
    } catch (e) {
      print('Login error: $e');
    }
  }
}
