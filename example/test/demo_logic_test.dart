import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:id_doc_kit/id_doc_kit.dart';
import 'package:id_doc_kit_example/features/playground/playground_model.dart';
import 'package:id_doc_kit_example/features/onboarding/onboarding_model.dart';
import 'package:id_doc_kit_example/shared/document_catalog.dart';
import 'package:id_doc_kit_example/shared/privacy.dart';

void main() {
  test('catalog represents every supported type exactly once', () {
    expect(documents.map((d) => d.type).toSet(), IdDocumentType.values.toSet());
    expect(documents.length, IdDocumentType.values.length);
  });
  for (final document in documents) {
    test('${document.title} synthetic valid and invalid fixtures', () {
      final validator = IdValidator.instance;
      expect(
        validator.validate(type: document.type, value: document.sample).isValid,
        isTrue,
      );
      expect(
        validator
            .validate(type: document.type, value: document.invalidSample)
            .isValid,
        isFalse,
      );
    });
  }
  test('playground sample, invalid, clear, unknown and auto flows', () {
    final model = PlaygroundModel();
    addTearDown(model.dispose);
    model.loadSample(valid: true);
    expect(model.result!.isValid, isTrue);
    model.loadSample(valid: false);
    expect(model.result!.isValid, isFalse);
    model.clear();
    expect(model.result, isNull);
    expect(model.controller.text, isEmpty);
    model.setAutomatic(true);
    for (final type in [
      IdDocumentType.aadhaar,
      IdDocumentType.pan,
      IdDocumentType.gstin,
      IdDocumentType.drivingLicense,
    ]) {
      model.controller.text = DemoDocument.forType(type).sample;
      expect(model.result!.type, type);
      expect(model.result!.isValid, isTrue);
    }
    model.controller.text = 'unrecognized';
    expect(model.result!.errorCode, 'UNKNOWN_TYPE');
    expect(sanitizedResult(model.result!)['type'], 'unknown');
    model.controller.text = '   ';
    expect(model.result, isNull);
  });
  test('formatting preserves validation and placeholder snippets', () {
    final model = PlaygroundModel();
    addTearDown(model.dispose);
    model.controller.text = 'abcpd1234f';
    model.setFormatting(true);
    expect(model.controller.text, 'ABCPD1234F');
    expect(model.code, contains('IdTextField'));
    expect(model.code, isNot(contains(model.controller.text)));
    model.setAutomatic(true);
    expect(model.code, contains('validateAuto'));
  });
  test('JSON hides full IDs, fragments and arbitrary metadata/errors', () {
    const result = IdDocumentResult(
      type: IdDocumentType.pan,
      rawValue: 'SECRET-RAW',
      normalizedValue: 'ABCPD1234F',
      isValid: false,
      errorCode: 'SECRET-ERROR',
      errorMessage: 'SECRET-RAW',
      metadata: {
        'pan': 'ABCPD1234F',
        'prefix': 'ABCPD',
        'nested': {'raw': 'SECRET-RAW'},
      },
    );
    final output = jsonEncode(sanitizedResult(result));
    for (final sensitive in ['SECRET', 'ABCPD1234F', 'ABCPD', 'nested']) {
      expect(output, isNot(contains(sensitive)));
    }
    expect(maskValue('123'), '••••');
    expect(maskValue('demo@example.test'), '[email redacted]');
    expect(maskValue(null), '—');
  });
  test(
    'onboarding accepts fictional data and summarizes without raw values',
    () {
      final model = OnboardingModel();
      addTearDown(model.dispose);
      expect(model.review(), isFalse);
      model.fillDemo();
      expect(model.errors, isEmpty);
      expect(model.progress, 1);
      expect(model.review(), isTrue);
      final summary = jsonEncode(model.summary);
      for (final key in model.fields.keys) {
        expect(summary, isNot(contains(model.fields[key]!.text)));
      }
      model.fields['name']!.text = 'Edited Demo';
      expect(model.summary, isNull);
      model.reset();
      expect(model.summary, isNull);
      expect(model.progress, lessThan(1));
      expect(model.fields.values.every((c) => c.text.isEmpty), isTrue);
    },
  );
  test(
    'Telangana mismatch uses state 36 and PAN consistency is example-only',
    () {
      final model = OnboardingModel();
      addTearDown(model.dispose);
      model.fillDemo(mismatch: true);
      expect(model.stateCode, '36');
      expect(model.resultFor('gstin')!.metadata?['stateCode'], '29');
      expect(model.errors['state'], contains('Telangana'));
      expect(model.review(), isFalse);
      model.chooseState('29');
      expect(model.errors, isEmpty);
      expect(model.review(), isTrue);
      model.fields['pan']!.text = 'ABCDE1234F';
      expect(model.errors['gstin'], contains('different PAN'));
      expect(model.summary, isNull);
    },
  );
}
