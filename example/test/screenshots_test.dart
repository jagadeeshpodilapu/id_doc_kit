// Opt-in visual documentation, not cross-platform pixel baselines.
import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:id_doc_kit_example/main.dart';
import 'package:id_doc_kit_example/shared/material.dart';
import 'widget_test.dart' show navigate, tapVisible, viewport;

const captureScreenshots = bool.fromEnvironment('CAPTURE_SCREENSHOTS');

Future<void> loadScreenshotFonts() async {
  final config = File('.dart_tool/package_config.json').absolute;
  final packages =
      (jsonDecode(config.readAsStringSync()) as Map)['packages'] as List;
  final flutter = packages.cast<Map>().firstWhere(
    (p) => p['name'] == 'flutter',
  );
  final root = Directory.fromUri(
    config.uri.resolve(flutter['rootUri'] as String),
  ).parent.parent;
  final fonts = Directory('${root.path}/bin/cache/artifacts/material_fonts');
  final loader = FontLoader('Roboto');
  for (final name in ['Roboto-Regular.ttf', 'Roboto-Bold.ttf']) {
    loader.addFont(
      Future.value(
        ByteData.sublistView(File('${fonts.path}/$name').readAsBytesSync()),
      ),
    );
  }
  await loader.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File('${fonts.path}/MaterialIcons-Regular.otf').readAsBytesSync(),
        ),
      ),
    );
  await icons.load();
  final monoFile = File('/System/Library/Fonts/Menlo.ttc');
  final mono = FontLoader('monospace')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          (monoFile.existsSync()
                  ? monoFile
                  : File('${fonts.path}/Roboto-Regular.ttf'))
              .readAsBytesSync(),
        ),
      ),
    );
  await mono.load();
  final fallback = FontLoader('Ahem')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File('${fonts.path}/Roboto-Regular.ttf').readAsBytesSync(),
        ),
      ),
    );
  await fallback.load();
}

void main() {
  if (captureScreenshots) setUpAll(loadScreenshotFonts);
  for (final width in [393.0, 1440.0]) {
    for (final page in ['Explore', 'Playground', 'Onboarding']) {
      testWidgets('capture $page $width', (tester) async {
        viewport(tester, width);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          const RepaintBoundary(
            key: Key('screenshot'),
            child: IdDocKitExampleApp(),
          ),
        );
        await tester.pumpAndSettle();
        if (page != 'Explore') await navigate(tester, page);
        if (page == 'Playground') {
          await tapVisible(tester, find.byKey(const Key('valid-sample')));
        }
        if (page == 'Onboarding') {
          await tapVisible(tester, find.byKey(const Key('fill-demo')));
        }
        // Start at the top after any ensureVisible used by interactions.
        final scroll = find
            .descendant(
              of: find.byKey(
                PageStorageKey<String>('${page.toLowerCase()}-scroll'),
              ),
              matching: find.byType(Scrollable),
            )
            .first;
        tester.state<ScrollableState>(scroll).position.jumpTo(0);
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(const Key('screenshot')),
          matchesGoldenFile(
            '../docs/screenshots/${page.toLowerCase()}-${width.toInt()}.png',
          ),
        );
      }, skip: !captureScreenshots);
    }
  }
  testWidgets('capture dark playground', (tester) async {
    viewport(tester, 1440);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const RepaintBoundary(
        key: Key('screenshot'),
        child: IdDocKitExampleApp(initialThemeMode: ThemeMode.dark),
      ),
    );
    await tester.pumpAndSettle();
    await navigate(tester, 'Playground');
    await tapVisible(tester, find.byKey(const Key('valid-sample')));
    final scroll = find
        .descendant(
          of: find.byKey(const PageStorageKey<String>('playground-scroll')),
          matching: find.byType(Scrollable),
        )
        .first;
    tester.state<ScrollableState>(scroll).position.jumpTo(0);
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(const Key('screenshot')),
      matchesGoldenFile('../docs/screenshots/playground-dark-1440.png'),
    );
  }, skip: !captureScreenshots);
}
