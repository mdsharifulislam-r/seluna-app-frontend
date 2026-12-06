import 'dart:io';

void main() async {
  final client = HttpClient()..connectionTimeout = Duration(seconds: 2);
  final targets = [
    'http://10.10.26.164:5002',
    'http://10.10.26.164:5001',
    'http://10.10.26.164:8000',
    'http://10.10.26.182:5002',
    'http://10.10.26.235:5002',
  ];

  for (final t in targets) {
    print('--- Probing $t ---');
    try {
      final req = await client.getUrl(Uri.parse('$t/api/v1/user/recommended-places'));
      final res = await req.close();
      print('StatusCode: ${res.statusCode}');
      final body = await res.transform(SystemEncoding().decoder).join();
      print('Response: ${body.substring(0, body.length > 200 ? 200 : body.length)}');
    } catch (e) {
      print('Failed /api/v1/...: $e');
      try {
        final req2 = await client.getUrl(Uri.parse(t));
        final res2 = await req2.close();
        print('Root StatusCode: ${res2.statusCode}');
      } catch (e2) {
        print('Root failed: $e2');
      }
    }
  }
}
