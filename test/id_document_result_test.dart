import 'package:flutter_test/flutter_test.dart';
import 'package:id_doc_kit/id_doc_kit.dart';

class _MustNotBeLogged {
  @override
  String toString() => throw StateError('Metadata must not be stringified');
}

void main() {
  test('printing a successful result redacts dummy IDs and metadata', () {
    const result = IdDocumentResult(
      type: IdDocumentType.pan,
      rawValue: ' abcde1234f ',
      normalizedValue: 'ABCDE1234F',
      isValid: true,
      confidence: 0.9,
      metadata: {
        'pan': 'ABCDE1234F',
        'last4': '1234',
        'nested': {'identifier': 'DUMMY-PRIVATE-ID'},
      },
    );

    final output = '$result'; // The same conversion used by print(result).
    expect(output, contains('[REDACTED]'));
    expect(output, contains('type: IdDocumentType.pan'));
    expect(output, contains('isValid: true'));
    expect(output, contains('confidence: 0.9'));
    for (final secret in [
      'abcde1234f',
      'ABCDE1234F',
      '1234',
      'DUMMY-PRIVATE-ID',
    ]) {
      expect(output, isNot(contains(secret)));
    }
    expect(result.rawValue, ' abcde1234f ');
    expect(result.normalizedValue, 'ABCDE1234F');
    expect(result.metadata?['pan'], 'ABCDE1234F');
  });

  test('failure output never traverses metadata or echoes custom errors', () {
    final metadata = <String, dynamic>{'DUMMY-PRIVATE-KEY': _MustNotBeLogged()};
    final result = IdDocumentResult(
      type: IdDocumentType.pan,
      rawValue: 'DUMMY-RAW-ID',
      isValid: false,
      errorCode: 'CUSTOM-DUMMY-RAW-ID',
      errorMessage: 'Rejected DUMMY-RAW-ID',
      metadata: metadata,
    );

    final output = result.toString();
    expect(output, contains('isValid: false'));
    expect(output, isNot(contains('DUMMY')));
    expect(output, isNot(contains('Rejected')));
    expect(result.errorCode, 'CUSTOM-DUMMY-RAW-ID');
    expect(result.errorMessage, 'Rejected DUMMY-RAW-ID');
    expect(result.normalizedValue, isNull);
    expect(result.metadata, same(metadata));
  });

  test('printing a result with null optional fields is safe', () {
    const result = IdDocumentResult(
      type: IdDocumentType.email,
      rawValue: '',
      isValid: false,
    );
    expect(result.toString(), contains('[REDACTED]'));
    expect(result.errorCode, isNull);
    expect(result.metadata, isNull);
  });
}
