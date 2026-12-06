import 'dart:io';

void main() async {
  print('Scanning 10.10.26.1..254 on ports [5000, 5001, 5002, 8000, 3000]...');
  final ports = [5002, 5000, 5001, 8000, 3000];
  final futures = <Future>[];
  for (int i = 1; i <= 254; i++) {
    final ip = '10.10.26.$i';
    for (final port in ports) {
      futures.add(Socket.connect(ip, port, timeout: Duration(milliseconds: 600)).then((s) {
        print('FOUND: $ip:$port');
        s.destroy();
      }).catchError((_) {}));
    }
  }
  await Future.wait(futures);
  print('Scan completed.');
}
