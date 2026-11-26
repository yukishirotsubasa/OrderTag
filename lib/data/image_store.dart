import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'database.dart';

/// Stores every image (menus, restaurant copies, icon pictures) as a file in
/// the app's private directory. The database only keeps file names.
class ImageStore {
  ImageStore(this.directory);

  final Directory directory;
  final _random = Random();

  static Future<ImageStore> open() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'images'));
    await dir.create(recursive: true);
    return ImageStore(dir);
  }

  File file(String fileName) => File(p.join(directory.path, fileName));

  String _newName(String sourcePath) {
    final ext = p.extension(sourcePath).toLowerCase();
    final stamp = DateTime.now().microsecondsSinceEpoch;
    return '${stamp}_${_random.nextInt(1 << 32)}${ext.isEmpty ? '.jpg' : ext}';
  }

  /// Copies an external file (picker result) into the store.
  Future<StoredImage> import(String sourcePath) async {
    final name = _newName(sourcePath);
    final target = await File(sourcePath).copy(file(name).path);
    final size = await _readSize(target);
    return StoredImage(name, size.$1, size.$2);
  }

  /// Duplicates a stored image so that two owners never share a file.
  Future<StoredImage> duplicate(StoredImage source) async {
    final name = _newName(source.fileName);
    await file(source.fileName).copy(file(name).path);
    return StoredImage(name, source.width, source.height);
  }

  Future<void> deleteAll(Iterable<String> fileNames) async {
    for (final name in fileNames) {
      final f = file(name);
      if (await f.exists()) await f.delete();
    }
  }

  Future<int> totalBytes() async {
    var total = 0;
    await for (final e in directory.list()) {
      if (e is File) total += await e.length();
    }
    return total;
  }

  static Future<(int, int)> _readSize(File f) async {
    // Fully decode (instead of reading the header) so EXIF orientation is
    // applied and the size matches what Image.file renders.
    final codec = await ui.instantiateImageCodec(await f.readAsBytes());
    final frame = await codec.getNextFrame();
    final size = (frame.image.width, frame.image.height);
    frame.image.dispose();
    codec.dispose();
    return size;
  }
}
