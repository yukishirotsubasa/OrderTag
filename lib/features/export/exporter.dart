import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/database.dart';
import '../../data/image_store.dart';
import '../../data/providers.dart';
import '../../widgets/haptics.dart';
import '../../widgets/sticker.dart';

enum ExportTarget { share, gallery }

/// Composites each image with its icons and shares / saves the results.
Future<void> exportImages(
  BuildContext context,
  WidgetRef ref,
  List<RecordImage> images,
  ExportTarget target,
) async {
  final messenger = ScaffoldMessenger.of(context);
  // Icons are scaled as they look when the image fills the screen width.
  final screenWidth = MediaQuery.sizeOf(context).width;
  final db = ref.read(databaseProvider);
  final store = ref.read(imageStoreProvider);

  // Rendering full-resolution PNGs takes a while and nothing else on screen
  // changes, so show that work is going on.
  final progress = messenger.showSnackBar(
    const SnackBar(
      duration: Duration(minutes: 5),
      content: Row(
        children: [
          SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
          SizedBox(width: 12),
          Text('處理中…'),
        ],
      ),
    ),
  );
  final files = <File>[];
  try {
    final styles = {for (final s in await db.watchIconStyles().first) s.id: s};
    final settings = await db.watchSettings().first;

    final tmp = await getTemporaryDirectory();
    // Previous exports are no longer needed once a new one starts.
    await for (final e in tmp.list()) {
      if (e is File && p.basename(e.path).startsWith('order_')) await e.delete();
    }
    for (final image in images) {
      final icons = await db.placedIconsOf(image.id);
      final bytes = await renderWithIcons(
        store: store,
        image: image,
        icons: icons,
        styles: styles,
        settings: settings,
        screenWidth: screenWidth,
      );
      final f = File(p.join(tmp.path, 'order_${image.id}_${DateTime.now().millisecondsSinceEpoch}.png'));
      await f.writeAsBytes(bytes);
      files.add(f);
    }
  } finally {
    progress.close();
  }

  switch (target) {
    case ExportTarget.share:
      await SharePlus.instance.share(ShareParams(files: [for (final f in files) XFile(f.path)]));
    case ExportTarget.gallery:
      try {
        if (!await Gal.hasPermission()) await Gal.requestPermission();
        for (final f in files) {
          await Gal.putImage(f.path);
        }
        Haptics.tap();
        messenger.showSnackBar(const SnackBar(content: Text('已存到相簿')));
      } on GalException catch (e) {
        Haptics.error();
        messenger.showSnackBar(SnackBar(content: Text('無法存到相簿（${e.type.message}）')));
      }
  }
}

/// Renders [image] at full resolution with its icons, returning PNG bytes.
Future<List<int>> renderWithIcons({
  required ImageStore store,
  required RecordImage image,
  required List<PlacedIcon> icons,
  required Map<int, IconStyle> styles,
  required AppSetting settings,
  required double screenWidth,
}) async {
  final codec = await ui.instantiateImageCodec(await store.file(image.fileName).readAsBytes());
  final base = (await codec.getNextFrame()).image;
  final w = base.width.toDouble();
  final h = base.height.toDouble();
  final factor = w / screenWidth;

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, w, h));
  canvas.drawImage(base, Offset.zero, Paint());

  for (final icon in icons) {
    final style = styles[icon.styleId];
    if (style == null) continue;
    final height = iconHeightFor(style, settings) * factor;
    final size = measureSticker(style.type, style.content, height);
    final rect = Rect.fromCenter(
      center: Offset(icon.x * w, icon.y * h),
      width: size.width,
      height: size.height,
    );
    ui.Image? picture;
    if (style.type == IconType.image) {
      picture = await loadStickerImage(store.file(style.content).path, targetWidth: 512);
    }
    paintSticker(canvas, rect, style.type, style.content, image: picture);
  }

  final out = await recorder.endRecording().toImage(base.width, base.height);
  final data = await out.toByteData(format: ui.ImageByteFormat.png);
  base.dispose();
  out.dispose();
  return data!.buffer.asUint8List();
}
