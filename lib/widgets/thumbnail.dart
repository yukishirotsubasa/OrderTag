import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';

class Thumbnail extends ConsumerWidget {
  const Thumbnail({super.key, required this.fileName, this.width = 40, this.height = 52});

  final String? fileName;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(imageStoreProvider);
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        width: width,
        height: height,
        child: fileName == null
            ? ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHighest)
            : Image.file(store.file(fileName!), fit: BoxFit.cover, cacheWidth: 160),
      ),
    );
  }
}
