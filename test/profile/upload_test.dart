import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_seluna_app/data/repositories/image_part.dart';
import 'package:travel_seluna_app/data/repositories/profile_repository.dart';

void main() {
  test('shown photo URLs become the paths the server stores', () {
    expect(
      ProfileRepository.galleryPath('http://host:5003/files/gallery/a-1.jpg'),
      '/gallery/a-1.jpg',
    );
    expect(ProfileRepository.galleryPath('/gallery/a.png'), '/gallery/a.png');
  });

  test('images are uploaded with their own content type', () async {
    final dir = await Directory.systemTemp.createTemp('seluna_upload');
    addTearDown(() => dir.delete(recursive: true));

    for (final entry in {
      'a.JPG': 'image/jpeg',
      'b.png': 'image/png',
      'c.heic': 'image/heic',
    }.entries) {
      final file = await File('${dir.path}/${entry.key}').writeAsBytes([1]);
      final part = await imagePart(file);
      expect(part.contentType.toString(), entry.value);
    }
  });
}
