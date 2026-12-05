import 'package:flutter/material.dart';

import 'haptics.dart';

Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  String? message,
  String confirmLabel = '刪除',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
        TextButton(
          onPressed: () {
            Haptics.confirm();
            Navigator.pop(context, true);
          },
          style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

Future<String?> askText(
  BuildContext context, {
  required String title,
  String initial = '',
  String? hint,
}) {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (context) {
      String? error;
      return StatefulBuilder(
        builder: (context, setState) {
          void submit() {
            final text = controller.text.trim();
            if (text.isEmpty) {
              setState(() => error = '請輸入名稱');
              return;
            }
            Navigator.pop(context, text);
          }

          return AlertDialog(
            title: Text(title),
            content: TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(hintText: hint, errorText: error),
              onChanged: (_) {
                if (error != null) setState(() => error = null);
              },
              onSubmitted: (_) => submit(),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
              TextButton(onPressed: submit, child: const Text('確定')),
            ],
          );
        },
      );
    },
  );
}

enum UnsavedChoice { discard, save, keepEditing }

Future<UnsavedChoice> askUnsavedChanges(BuildContext context) async {
  final result = await showDialog<UnsavedChoice>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('放棄修改？'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, UnsavedChoice.discard),
          child: const Text('放棄'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, UnsavedChoice.save),
          child: const Text('儲存'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, UnsavedChoice.keepEditing),
          child: const Text('繼續編輯'),
        ),
      ],
    ),
  );
  return result ?? UnsavedChoice.keepEditing;
}

/// Two-choice picker returning the chosen value (null when dismissed).
Future<T?> askChoice<T>(
  BuildContext context, {
  required String title,
  required Map<String, T> options,
}) {
  return showDialog<T>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(title),
      children: [
        for (final e in options.entries)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, e.value),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(e.key),
            ),
          ),
      ],
    ),
  );
}

/// After a camera shot: take another one (true) or finish (false).
/// Dismissing the dialog counts as finishing.
Future<bool> askTakeAnother(BuildContext context, int count) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text('已拍 $count 張'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('完成')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('再拍一張')),
      ],
    ),
  );
  return result ?? false;
}
