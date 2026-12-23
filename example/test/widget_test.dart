import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:id_doc_kit_example/main.dart';
import 'package:id_doc_kit_example/shared/components.dart';
import 'package:id_doc_kit_example/shared/material.dart';

Future<void> tapVisible(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> navigate(WidgetTester tester, String label) async {
  final sidebar = find.byKey(Key('nav-${label.toLowerCase()}'));
  await tapVisible(
    tester,
    sidebar.evaluate().isNotEmpty ? sidebar : find.text(label).last,
  );
}

void viewport(WidgetTester tester, double width) {
  tester.view.physicalSize = Size(width, 1000);
  tester.view.devicePixelRatio = 1;
}

void main() {
  for (final width in [360.0, 393.0, 744.0, 1024.0, 1440.0]) {
    for (final dark in [false, true]) {
      testWidgets('all screens fit $width ${dark ? 'dark' : 'light'}', (
        tester,
      ) async {
        viewport(tester, width);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          IdDocKitExampleApp(
            initialThemeMode: dark ? ThemeMode.dark : ThemeMode.light,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await navigate(tester, 'Playground');
        await tapVisible(tester, find.byKey(const Key('valid-sample')));
        expect(find.text('Valid format'), findsOneWidget);
        await tapVisible(tester, find.byKey(const Key('invalid-sample')));
        expect(find.text('Invalid format'), findsOneWidget);
        await tapVisible(tester, find.byKey(const Key('clear-input')));
        expect(find.text('Your result will appear here.'), findsOneWidget);
        await navigate(tester, 'Onboarding');
        await tapVisible(tester, find.byKey(const Key('state-mismatch')));
        expect(
          find.textContaining('GSTIN state does not match'),
          findsOneWidget,
        );
        await tapVisible(tester, find.byKey(const Key('fill-demo')));
        await tapVisible(tester, find.byKey(const Key('review-business')));
        expect(find.byKey(const Key('business-summary')), findsOneWidget);
        await tapVisible(tester, find.byKey(const Key('reset-onboarding')));
        expect(find.byKey(const Key('business-summary')), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }
  testWidgets(
    'search and Try It select the document; input survives resize/navigation',
    (tester) async {
      viewport(tester, 1440);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const IdDocKitExampleApp());
      await tester.enterText(find.byKey(const Key('document-search')), 'GSTIN');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('try-pan')), findsNothing);
      await tapVisible(tester, find.byKey(const Key('try-gstin')));
      await tapVisible(tester, find.byKey(const Key('valid-sample')));
      final before = tester
          .widget<TextField>(find.byKey(const Key('playground-input')))
          .controller!
          .text;
      viewport(tester, 360);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('playground-input')))
            .controller!
            .text,
        before,
      );
      await navigate(tester, 'Explore');
      await navigate(tester, 'Playground');
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('playground-input')))
            .controller!
            .text,
        before,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('formatter, auto mode, clipboard and keyboard interaction', (
    tester,
  ) async {
    viewport(tester, 1440);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final clipboard = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(const IdDocKitExampleApp());
    await navigate(tester, 'Playground');
    await tester.enterText(
      find.byKey(const Key('playground-input')),
      'abcpd1234f',
    );
    await tapVisible(tester, find.byKey(const Key('formatter-toggle')));
    expect(find.text('ABCPD1234F'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('auto-detect-toggle')));
    expect(find.text('Valid format'), findsOneWidget);
    await tapVisible(
      tester,
      find.byKey(const PageStorageKey<String>('json-preview')),
    );
    final json = tester
        .widget<CodePanel>(
          find.descendant(
            of: find.byKey(const PageStorageKey<String>('json-preview')),
            matching: find.byType(CodePanel),
          ),
        )
        .code;
    expect(json, contains('normalizedValue'));
    expect(json, isNot(contains('ABCPD1234F')));
    await tapVisible(tester, find.byKey(const Key('copy-code')));
    expect(clipboard.single, contains('validateAuto'));
    expect(clipboard.single, isNot(contains('ABCPD1234F')));
    expect(find.text('Copied to clipboard'), findsOneWidget);
    await tester.showKeyboard(find.byKey(const Key('playground-input')));
    final previousFocus = FocusManager.instance.primaryFocus;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, isNotNull);
    expect(FocusManager.instance.primaryFocus, isNot(same(previousFocus)));
    await tapVisible(tester, find.byKey(const Key('theme-toggle')));
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('mobile controls have labeled, accessible touch targets', (
    tester,
  ) async {
    viewport(tester, 393);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semantics = tester.ensureSemantics();

    try {
      await tester.pumpWidget(const IdDocKitExampleApp());
      await navigate(tester, 'Playground');
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    } finally {
      semantics.dispose();
    }
  });
}
