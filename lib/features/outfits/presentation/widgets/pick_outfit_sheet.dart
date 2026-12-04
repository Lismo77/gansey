import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../wardrobe/data/item_repository.dart';
import '../../../wardrobe/domain/item.dart';
import '../../data/outfit_repository.dart';
import '../../domain/outfit.dart';
import 'outfit_collage.dart';

/// Lets the user pick one of their saved outfits. Returns its id, or null if
/// the sheet was dismissed.
Future<int?> showPickOutfitSheet(BuildContext context) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      builder: (_, controller) => _PickOutfitList(controller: controller),
    ),
  );
}

class _PickOutfitList extends ConsumerWidget {
  const _PickOutfitList({required this.controller});

  final ScrollController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final outfits = [
      ...ref.watch(outfitsProvider).valueOrNull ?? const <Outfit>[]
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final items = ref.watch(itemsProvider).valueOrNull ?? const <Item>[];
    final byId = {for (final i in items) i.id!: i};

    return ListView(
      controller: controller,
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child:
              Text('Add to which outfit?', style: theme.textTheme.titleMedium),
        ),
        if (outfits.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No saved outfits yet. Use "New outfit" instead.'),
          ),
        for (final outfit in outfits)
          ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox.square(
                dimension: 48,
                child: OutfitCollage(
                  items: orderForDisplay(
                      outfit.itemIds.map((id) => byId[id]).whereType<Item>()),
                  iconSize: 16,
                ),
              ),
            ),
            title: Text(outfit.name),
            subtitle: Text(outfit.isUniform
                ? 'Uniform'
                : '${outfit.itemIds.length} '
                    '${outfit.itemIds.length == 1 ? 'piece' : 'pieces'}'),
            onTap: () => Navigator.pop(context, outfit.id),
          ),
      ],
    );
  }
}
