import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gansey/features/wardrobe/data/item_repository.dart';
import 'package:gansey/features/wardrobe/domain/item.dart';
import 'package:gansey/features/wardrobe/presentation/wardrobe_screen.dart';
import 'package:gansey/features/wear_log/data/wear_log_repository.dart';
import 'package:gansey/features/wear_log/domain/wear_entry.dart';

// #59: add selected items to today's outfit, a saved outfit or a new one.
Future<void> _selectOxford(WidgetTester tester, List<WearEntry> log) async {
  // Pixel 8 width: the title must still fit beside the actions.
  tester.view.physicalSize = const Size(412, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      itemsProvider.overrideWith((ref) async => const [
            Item(id: 1, name: 'Oxford', category: ItemCategory.top),
            Item(id: 2, name: 'Chinos', category: ItemCategory.bottom),
          ]),
      wearLogProvider.overrideWith((ref) async => log),
    ],
    child: const MaterialApp(home: WardrobeScreen()),
  ));
  await tester.pumpAndSettle();
  await tester.longPress(find.text('Oxford'));
  await tester.pump();
}

/// Test text is drawn in Ahem (every letter a full square), which makes it
/// about twice as wide as on a phone. Load the real Roboto from the Flutter
/// SDK so the width check means something.
Future<void> _loadRoboto() async {
  final root = Platform.environment['FLUTTER_ROOT']!;
  final bytes = File('$root/bin/cache/artifacts/material_fonts/'
          'Roboto-Regular.ttf')
      .readAsBytesSync();
  await (FontLoader('Roboto')
        ..addFont(Future.value(ByteData.sublistView(bytes))))
      .load();
}

void main() {
  setUpAll(_loadRoboto);

  testWidgets('"Add to" menu offers today\'s outfit while wearing something',
      (tester) async {
    final now = DateTime.now();
    await _selectOxford(tester, [
      WearEntry(id: 1, wornOn: now, wornAt: now, itemIds: const [2]),
    ]);
    final title = tester.renderObject<RenderParagraph>(find.text('1 selected'));
    expect(title.didExceedMaxLines, isFalse, reason: 'title is cut off');

    await tester.tap(find.byTooltip('Add to…'));
    await tester.pumpAndSettle();
    expect(find.text("Today's outfit"), findsOneWidget);
    expect(find.text('A saved outfit…'), findsOneWidget);
    expect(find.text('New outfit'), findsOneWidget);
  });

  testWidgets('delete is in the overflow menu', (tester) async {
    await _selectOxford(tester, const []);
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete 1 item?'), findsOneWidget);
  });

  testWidgets('no "Add to today" when nothing is logged today', (tester) async {
    await _selectOxford(tester, const []);
    expect(find.byTooltip("Add to today's outfit"), findsNothing);
    expect(find.byTooltip('Wore these today'), findsOneWidget);
  });
}
