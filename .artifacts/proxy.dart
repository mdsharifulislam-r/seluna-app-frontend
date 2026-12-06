import 'dart:io';

void main() async {
  final server = await ServerSocket.bind(InternetAddress.anyIPv4, 5002);
  stdout.writeln('TCP Proxy listening on port 5002 -> 10.10.26.164:5002');
  
  await for (final client in server) {
    try {
      final target = await Socket.connect('10.10.26.164', 5002);
      client.listen(
        (data) => target.add(data),
        onDone: () => target.close(),
        onError: (e) => target.destroy(),
      );
      target.listen(
        (data) => client.add(data),
        onDone: () => client.close(),
        onError: (e) => client.destroy(),
      );
    } catch (e) {
      client.destroy();
    }
  }
}
