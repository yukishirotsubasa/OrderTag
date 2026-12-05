import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../widgets/dialogs.dart';
import 'database.dart';
import 'image_store.dart';
import 'providers.dart';

enum PickSource { camera, gallery }

const _systemChannel = MethodChannel('ordertag/system');
const _maxSide = 2048.0;

Future<void> openAppSettings() => _systemChannel.invokeMethod('openAppSettings');

/// Picks menu images and stores them in the app directory (long side
/// ≤ 2048px). Gallery: multi-select. Camera: after every shot the user is
/// asked whether to take another one, so several shots can be added at once.
/// Empty when cancelled before any image was taken.
Future<List<StoredImage>> pickMenuImages(
  BuildContext context,
  ImageStore store,
  PickSource source,
) async {
  final picker = ImagePicker();
  final messenger = ScaffoldMessenger.of(context);
  final result = <StoredImage>[];
  try {
    if (source == PickSource.camera) {
      while (true) {
        final shot = await picker.pickImage(
          source: ImageSource.camera,
          maxWidth: _maxSide,
          maxHeight: _maxSide,
          imageQuality: 90,
        );
        if (shot == null) break; // camera cancelled: keep what we already have
        result.add(await _importAndDiscard(store, shot));
        if (!context.mounted || !await askTakeAnother(context, result.length)) break;
      }
    } else {
      final files = await picker.pickMultiImage(
        maxWidth: _maxSide,
        maxHeight: _maxSide,
        imageQuality: 90,
      );
      for (final f in files) {
        result.add(await _importAndDiscard(store, f));
      }
    }
    return result;
  } on PlatformException catch (e) {
    if (e.code == 'camera_access_denied' || e.code == 'photo_access_denied') {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('沒有相機權限'),
          action: SnackBarAction(label: '前往設定', onPressed: openAppSettings),
        ),
      );
      return result; // shots taken before the denial are kept
    }
    rethrow;
  }
}

/// Copies the picker result into the store, then removes the picker's
/// temporary copy (image_picker writes scaled files into the app cache).
Future<StoredImage> _importAndDiscard(ImageStore store, XFile f) async {
  final stored = await store.import(f.path);
  try {
    await File(f.path).delete();
  } on FileSystemException {
    // Not ours to delete (or already gone); harmless.
  }
  return stored;
}

/// Picks one small picture for an image icon.
Future<StoredImage?> pickIconImage(WidgetRef ref) async {
  final f = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 512,
    maxHeight: 512,
    imageQuality: 90,
  );
  if (f == null) return null;
  return _importAndDiscard(ref.read(imageStoreProvider), f);
}

/// Bottom sheet asking camera or gallery.
Future<PickSource?> askPickSource(BuildContext context) {
  return showModalBottomSheet<PickSource>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('拍照'),
            onTap: () => Navigator.pop(context, PickSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('相簿（可多選）'),
            onTap: () => Navigator.pop(context, PickSource.gallery),
          ),
        ],
      ),
    ),
  );
}

String _two(int v) => v.toString().padLeft(2, '0');

/// `YYYY-MM-DD HH:mm`
String timeRecordName(DateTime t) =>
    '${t.year}-${_two(t.month)}-${_two(t.day)} ${_two(t.hour)}:${_two(t.minute)}';

/// `餐廳名 YYYY/MM/DD`
String restaurantRecordName(String restaurant, DateTime t) =>
    '$restaurant ${t.year}/${_two(t.month)}/${_two(t.day)}';
