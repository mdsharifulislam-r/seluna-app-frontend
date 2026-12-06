import 'dart:io';

void main() async {
  final ip = '10.10.26.164';
  print('Scanning $ip ports 4000-9000...');
  final futures = <Future>[];
  for (int port = 4000; port <= 9000; port++) {
    futures.add(Socket.connect(ip, port, timeout: Duration(milliseconds: 300)).then((s) {
      print('FOUND OPEN PORT on $ip: $port');
      s.destroy();
    }).catchError((_) {}));
    if (futures.length >= 100) {
      await Future.wait(futures);
      futures.clear();
    }
  }
  await Future.wait(futures);
  print('Done scanning $ip.');
}
