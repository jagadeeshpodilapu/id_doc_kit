// Legacy Material types are intentionally supported across Flutter versions.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:id_doc_kit/id_doc_kit.dart';

void main() {
  test('PIN formatting handles partial, empty and overlong input safely', () {
    expect(IdFormatter.format(IdDocumentType.pinCode, '12a'), '12');
    expect(IdFormatter.format(IdDocumentType.pinCode, ' '), '');
    expect(IdFormatter.format(IdDocumentType.pinCode, '5600019'), '5600019');
    expect(idFormFieldValidator(IdDocumentType.pinCode)('5600019'), isNotNull);
  });

  test('Aadhaar formatting preserves excess digits for length validation', () {
    const input = '1234567890123456';
    final formatted = IdFormatter.format(IdDocumentType.aadhaar, input);
    expect(formatted.replaceAll(' ', ''), input);
    expect(idFormFieldValidator(IdDocumentType.aadhaar)(input), isNotNull);
  });

  test('auto detection dispatches a full GSTIN to its validator', () {
    // Synthetic base-36 fixture: body weighted sum 184 gives check digit W.
    final result = IdValidator.instance.validateAuto('29abcde1234f1zw');
    expect(result.type, IdDocumentType.gstin);
    expect(result.isValid, isTrue);
    expect(result.normalizedValue, '29ABCDE1234F1ZW');
    final invalid = IdValidator.instance.validateAuto('29ABCDE1234F1Z0');
    expect(invalid.type, IdDocumentType.gstin);
    expect(invalid.isValid, isFalse);
  });

  test('formatters preserve composition and selection ranges', () {
    final formatter = PanInputFormatter();
    const composing = TextEditingValue(
      text: 'abc',
      composing: TextRange(start: 0, end: 3),
      selection: TextSelection.collapsed(offset: 3),
    );
    expect(
      formatter.formatEditUpdate(TextEditingValue.empty, composing),
      composing,
    );
    const selected = TextEditingValue(
      text: 'abcde1234f',
      selection: TextSelection(baseOffset: 2, extentOffset: 5),
    );
    final formatted = formatter.formatEditUpdate(
      TextEditingValue.empty,
      selected,
    );
    expect(formatted.text, 'ABCDE1234F');
    expect(formatted.selection, selected.selection);
  });

  for (final custom in [false, true]) {
    testWidgets('controller ownership survives replacement (custom=$custom)', (
      tester,
    ) async {
      final external = TextEditingController(text: 'ABCDE1234F');
      Widget field(TextEditingController? controller) => MaterialApp(
        home: Scaffold(
          body: custom
              ? IdField(
                  type: IdDocumentType.pan,
                  controller: controller,
                  builder: (_, c, result) => TextField(controller: c),
                )
              : IdTextField(type: IdDocumentType.pan, controller: controller),
        ),
      );
      await tester.pumpWidget(field(external));
      await tester.pumpWidget(field(null));
      // The caller-owned controller must remain usable after detachment.
      void listener() {}
      external.addListener(listener);
      external.text = 'ABCPD1234F';
      external.removeListener(listener);
      final internal = tester
          .widget<TextField>(find.byType(TextField))
          .controller!;
      await tester.pumpWidget(field(external));
      expect(() => internal.addListener(listener), throwsFlutterError);
      await tester.pumpWidget(const SizedBox.shrink());
      external.addListener(listener);
      external.removeListener(listener);
      external.dispose();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('IdField refreshes values, metadata and type at equal validity', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'ABCDE1234F');
    IdDocumentResult? latest;
    Widget field(IdDocumentType type) => MaterialApp(
      home: IdField(
        type: type,
        controller: controller,
        builder: (_, c, result) {
          latest = result;
          return const SizedBox();
        },
      ),
    );
    await tester.pumpWidget(field(IdDocumentType.pan));
    expect(latest!.normalizedValue, 'ABCDE1234F');
    controller.text = 'ABCPD1234F';
    await tester.pump();
    expect(latest!.normalizedValue, 'ABCPD1234F');
    expect(latest!.metadata?['holderType'], 'Individual');
    await tester.pumpWidget(field(IdDocumentType.voterId));
    expect(latest!.type, IdDocumentType.voterId);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  test('fallback UI messages use existing metadata', () {
    final result = IdValidator.instance.validate(
      type: IdDocumentType.drivingLicense,
      value: 'ZZ0119990001234',
    );
    expect(result.errorCode, isNull);
    expect(result.friendlyMessage, contains('Please confirm'));
  });
}
