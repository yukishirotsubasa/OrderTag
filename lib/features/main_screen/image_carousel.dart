import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';

/// Large looping image picker shown over the image area.
/// Uses a virtual page index so swiping wraps around in both directions.
class ImageCarousel extends ConsumerWidget {
  const ImageCarousel({
    super.key,
    required this.images,
    required this.controller,
    required this.currentIndex,
    required this.onPageChanged,
    required this.onConfirm,
    required this.onAdd,
    required this.onLongPress,
  });

  /// Base used so that the first image sits in the middle of the virtual range.
  static const loopBase = 10000;

  final List<RecordImage> images;
  final PageController controller;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onConfirm;
  final VoidCallback onAdd;
  final void Function(int index) onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(imageStoreProvider);
    final theme = Theme.of(context);
    final n = images.length;

    return ColoredBox(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Column(
        children: [
          const SizedBox(height: 10),
          IconButton.filled(
            tooltip: '新增圖片',
            onPressed: onAdd,
            icon: const Icon(Icons.add),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: n == 0
                ? const SizedBox.shrink()
                : PageView.builder(
                    controller: controller,
                    itemCount: n == 1 ? 1 : null,
                    onPageChanged: (page) => onPageChanged(page % n),
                    itemBuilder: (context, page) {
                      final index = page % n;
                      final isCurrent = index == currentIndex;
                      return GestureDetector(
                        onTap: () {
                          if (isCurrent) {
                            onConfirm();
                          } else {
                            controller.animateToPage(
                              page,
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOut,
                            );
                          }
                        },
                        onLongPress: () => onLongPress(index),
                        child: AnimatedPadding(
                          duration: const Duration(milliseconds: 200),
                          padding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: isCurrent ? 8 : 32,
                          ),
                          child: Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isCurrent ? theme.colorScheme.primary : Colors.transparent,
                                  width: 3,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(2),
                                child: Opacity(
                                  opacity: isCurrent ? 1 : 0.55,
                                  child: Image.file(
                                    store.file(images[index].fileName),
                                    fit: BoxFit.contain,
                                    cacheWidth: 1024,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
