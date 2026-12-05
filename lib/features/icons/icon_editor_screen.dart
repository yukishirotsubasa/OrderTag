import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/image_import.dart';
import '../../data/providers.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/haptics.dart';
import '../../widgets/sticker.dart';

const _emojis = [
  '✅', '❤️', '⭐', '🌶️', '🧊', '🔥', '👍', '👎', '❗', '❓', //
  '🍜', '🍚', '🥤', '🧋', '☕', '🍵', '🍺', '🍰', '🥗', '🍗',
  '🐟', '🦐', '🥩', '🍳', '🥟', '🍤', '🙋', '👶', '🎂', '💯',
];

class _Snapshot {
  const _Snapshot(this.type, this.content, this.useGlobal, this.scale, this.pinned);
  final IconType type;
  final String content;
  final bool useGlobal;
  final double scale;
  final bool pinned;

  bool same(_Snapshot o) =>
      type == o.type &&
      content == o.content &&
      useGlobal == o.useGlobal &&
      (useGlobal || scale == o.scale) &&
      pinned == o.pinned;
}

/// Creates ([styleId] null) or edits an icon style.
class IconEditorScreen extends ConsumerStatefulWidget {
  const IconEditorScreen({super.key, this.styleId});

  final int? styleId;

  @override
  ConsumerState<IconEditorScreen> createState() => _IconEditorScreenState();
}

class _IconEditorScreenState extends ConsumerState<IconEditorScreen> {
  final _text = TextEditingController();
  IconType _type = IconType.text;
  String _emoji = '';
  String _imageFile = '';
  bool _useGlobal = true;
  double _scale = 1.0;
  bool _pinned = false;
  String? _error;
  IconStyle? _original;
  late _Snapshot _initial;

  /// Picture files picked in this session that may need cleanup.
  final _pickedFiles = <String>{};

  AppDatabase get _db => ref.read(databaseProvider);

  @override
  void initState() {
    super.initState();
    _initial = _snapshot();
    _text.addListener(() => setState(() => _error = null));
    if (widget.styleId != null) _load();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final styles = await _db.watchIconStyles().first;
    final s = styles.firstWhere((e) => e.id == widget.styleId);
    if (!mounted) return;
    setState(() {
      _original = s;
      _type = s.type;
      switch (s.type) {
        case IconType.text:
          _text.text = s.content;
        case IconType.emoji:
          _emoji = s.content;
        case IconType.image:
          _imageFile = s.content;
      }
      _useGlobal = s.sizeOverride == null;
      _scale = s.sizeOverride ?? 1.0;
      _pinned = s.pinned;
      _initial = _snapshot();
    });
  }

  String get _content => switch (_type) {
    IconType.text => _text.text.trim(),
    IconType.emoji => _emoji,
    IconType.image => _imageFile,
  };

  _Snapshot _snapshot() => _Snapshot(_type, _content, _useGlobal, _scale, _pinned);

  bool get _dirty => !_snapshot().same(_initial);

  Future<bool> _save() async {
    final content = _content;
    if (content.isEmpty) {
      setState(() => _error = switch (_type) {
        IconType.text => '請輸入文字或數字',
        IconType.emoji => '請選擇 Emoji',
        IconType.image => '請選擇圖片',
      });
      return false;
    }
    final sizeOverride = _useGlobal ? null : _scale;
    final original = _original;
    if (original == null) {
      await _db.insertStyle(
        IconStylesCompanion.insert(
          type: _type,
          content: content,
          sizeOverride: Value(sizeOverride),
          pinned: Value(_pinned),
          pinOrder: Value(_pinned ? await _db.nextPinOrder() : 0),
          lastUsedAt: Value(DateTime.now()),
        ),
      );
    } else {
      await _db.updateStyle(
        original.id,
        IconStylesCompanion(
          type: Value(_type),
          content: Value(content),
          sizeOverride: Value(sizeOverride),
        ),
      );
      if (original.pinned != _pinned) await _db.setPinned(original.id, _pinned);
    }
    // Remove picture files that are no longer referenced.
    final unused = {..._pickedFiles};
    if (original?.type == IconType.image && original!.content != content) {
      unused.add(original.content);
    }
    if (_type == IconType.image) unused.remove(content);
    await ref.read(imageStoreProvider).deleteAll(unused);
    _initial = _snapshot();
    return true;
  }

  Future<void> _close() async {
    final navigator = Navigator.of(context);
    if (!_dirty) {
      navigator.pop();
      return;
    }
    final choice = await askUnsavedChanges(context);
    switch (choice) {
      case UnsavedChoice.discard:
        await ref.read(imageStoreProvider).deleteAll(_pickedFiles);
        navigator.pop();
      case UnsavedChoice.save:
        if (await _save()) navigator.pop();
      case UnsavedChoice.keepEditing:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider).valueOrNull;
    final height = iconBaseHeight * (_useGlobal ? (settings?.globalScale ?? 1.0) : _scale);
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: const Icon(Icons.close), onPressed: _close),
          title: Text(widget.styleId == null ? '新增圖標' : '編輯圖標'),
          actions: [
            TextButton(
              onPressed: () async {
                final navigator = Navigator.of(context);
                if (await _save()) navigator.pop();
              },
              child: const Text('完成'),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<IconType>(
              segments: const [
                ButtonSegment(value: IconType.text, label: Text('文字/數字')),
                ButtonSegment(value: IconType.emoji, label: Text('Emoji')),
                ButtonSegment(value: IconType.image, label: Text('圖片')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
                _error = null;
              }),
            ),
            const SizedBox(height: 16),
            ..._buildContentInput(theme),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(_error!, style: TextStyle(color: theme.colorScheme.error, fontSize: 13)),
              ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('使用全域大小'),
              value: _useGlobal,
              onChanged: (v) => setState(() => _useGlobal = v),
            ),
            if (!_useGlobal)
              Row(
                children: [
                  Expanded(
                    child: Slider(
                      min: minIconScale,
                      max: maxIconScale,
                      divisions: 15,
                      value: _scale,
                      label: '×${_scale.toStringAsFixed(1)}',
                      onChanged: (v) {
                        if (v != _scale) Haptics.tick();
                        setState(() => _scale = v);
                      },
                    ),
                  ),
                  Text('×${_scale.toStringAsFixed(1)}'),
                ],
              ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text('釘選到常用'),
              value: _pinned,
              onChanged: (v) => setState(() => _pinned = v ?? false),
            ),
            const SizedBox(height: 8),
            Text('預覽', style: theme.textTheme.labelMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final bg in const [Color(0xFFF1EFE8), Color(0xFF2C2C2A), Color(0xFFA32D2D)])
                  Expanded(
                    child: Container(
                      height: 128,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                      alignment: Alignment.center,
                      child: _content.isEmpty
                          ? null
                          : FittedBox(
                              fit: BoxFit.scaleDown,
                              child: IconSticker(type: _type, content: _content, height: height),
                            ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildContentInput(ThemeData theme) {
    switch (_type) {
      case IconType.text:
        return [
          TextField(
            controller: _text,
            decoration: const InputDecoration(
              labelText: '文字或數字',
              hintText: '小辣',
              border: OutlineInputBorder(),
            ),
          ),
        ];
      case IconType.emoji:
        return [
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final e in _emojis)
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    Haptics.tick();
                    setState(() {
                      _emoji = e;
                      _error = null;
                    });
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _emoji == e ? theme.colorScheme.primaryContainer : null,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(e, style: const TextStyle(fontSize: 24)),
                  ),
                ),
            ],
          ),
        ];
      case IconType.image:
        return [
          OutlinedButton.icon(
            onPressed: () async {
              final img = await pickIconImage(ref);
              if (img == null) return;
              setState(() {
                _pickedFiles.add(img.fileName);
                _imageFile = img.fileName;
                _error = null;
              });
            },
            icon: const Icon(Icons.photo_library_outlined),
            label: Text(_imageFile.isEmpty ? '從相簿選擇' : '更換圖片'),
          ),
        ];
    }
  }
}
