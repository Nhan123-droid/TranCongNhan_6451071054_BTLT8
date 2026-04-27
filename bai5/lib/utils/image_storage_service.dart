import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class ImageStorageService {
  static const String _tinyPngBase64 =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO6wR1UAAAAASUVORK5CYII=';

  Future<String> saveFakeImage() async {
    final appDirectory = await getApplicationDocumentsDirectory();
    final imagesDirectory = Directory(
      path.join(appDirectory.path, 'offline_images'),
    );

    if (!await imagesDirectory.exists()) {
      await imagesDirectory.create(recursive: true);
    }

    final fileName = 'img_${DateTime.now().millisecondsSinceEpoch}.png';
    final file = File(path.join(imagesDirectory.path, fileName));
    await file.writeAsBytes(_fakeImageBytes, flush: true);
    return file.path;
  }

  Uint8List get _fakeImageBytes => base64Decode(_tinyPngBase64);
}
