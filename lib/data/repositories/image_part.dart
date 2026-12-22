import 'dart:io';
import 'package:dio/dio.dart';

/// The server checks the type of every uploaded image, so send the real one
/// instead of Dio's generic binary type.
Future<MultipartFile> imagePart(File file) {
  final name = file.path.split('/').last.split('\\').last;
  final extension = name.split('.').last.toLowerCase();
  final subtype = const {'png': 'png', 'webp': 'webp', 'heic': 'heic'}[extension];
  return MultipartFile.fromFile(
    file.path,
    filename: name,
    contentType: DioMediaType('image', subtype ?? 'jpeg'),
  );
}
