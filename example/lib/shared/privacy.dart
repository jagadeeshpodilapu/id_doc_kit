import 'package:id_doc_kit/id_doc_kit.dart';

String maskValue(String? value) {
  if (value == null || value.isEmpty) return '—';
  final clean = value.replaceAll(RegExp(r'\s'), '');
  if (clean.contains('@')) return '[email redacted]';
  if (clean.length <= 4) return '••••';
  return '•••• •••• ${clean.substring(clean.length - 4)}';
}

// Whitelist descriptive metadata. Identifier fragments and arbitrary text never pass through.
Map<String, Object?> safeMetadata(IdDocumentResult result) {
  const keys = {
    'stateCode',
    'stateName',
    'country',
    'holderType',
    'holderTypeCode',
    'year',
    'isLegacy',
    'isFallback',
  };
  return {
    for (final entry in (result.metadata ?? {}).entries)
      if (keys.contains(entry.key)) entry.key: entry.value,
  };
}

String safeError(IdDocumentResult result) {
  if (result.isValid) return '';
  if (result.errorCode == 'UNKNOWN_TYPE') {
    return 'No supported type detected. Try Aadhaar, PAN, GSTIN or driving license.';
  }
  if (result.errorCode?.contains('CHECKSUM') ?? false) {
    return 'The checksum does not match. Check the entered characters.';
  }
  return switch (result.type) {
    IdDocumentType.aadhaar =>
      'Enter a 12-digit UID. A 16-digit VID is not supported.',
    IdDocumentType.pan => 'Expected 5 letters, 4 digits and 1 letter.',
    IdDocumentType.gstin =>
      'Expected 15 characters: state code, PAN, entity, Z and check character.',
    IdDocumentType.drivingLicense =>
      'Expected a state prefix, RTO, year and numeric serial.',
    IdDocumentType.voterId => 'Expected 2–3 letters followed by 7 digits.',
    IdDocumentType.passport =>
      'Expected an accepted letter prefix followed by 7 digits.',
    IdDocumentType.pinCode => 'Expected 6 digits, beginning with 1–9.',
    IdDocumentType.phone => 'Expected an Indian mobile number with 10 digits.',
    IdDocumentType.email =>
      'Enter an email with a local part and a valid domain format.',
  };
}

Map<String, Object?> sanitizedResult(IdDocumentResult result) => {
  'type': result.errorCode == 'UNKNOWN_TYPE' ? 'unknown' : result.type.name,
  'isValidFormat': result.isValid,
  'normalizedValue': maskValue(result.normalizedValue),
  'confidence': result.confidence,
  'error': result.isValid ? null : safeError(result),
  'metadata': safeMetadata(result),
};

String integrationCode(
  IdDocumentType type, {
  bool auto = false,
  bool widget = false,
}) {
  const header = "import 'package:id_doc_kit/id_doc_kit.dart';\n\n";
  if (widget) {
    return "// Legacy Material application\n// ignore: deprecated_member_use\nimport 'package:flutter/material.dart';\n$header"
        "Widget buildDocumentField() => IdTextField(\n"
        "  type: IdDocumentType.${type.name},\n"
        "  autoFormat: true,\n"
        "  decoration: const InputDecoration(\n"
        "    labelText: 'Document number',\n"
        "  ),\n);";
  }
  if (auto) {
    return "${header}void validateDocument() {\n"
        "  final result = IdValidator.instance.validateAuto(\n"
        "    '<AADHAAR_OR_PAN_OR_GSTIN_OR_DL>',\n"
        "  );\n"
        "  if (result.isValid) {\n"
        "    // Continue your application flow.\n"
        "  }\n}\n// Local structure only; no identity verification.";
  }
  return "${header}void validateDocument() {\n"
      "  final result = IdValidator.instance.validate(\n"
      "    type: IdDocumentType.${type.name},\n"
      "    value: '<YOUR_${type.name.toUpperCase()}>',\n"
      "  );\n\n"
      "  if (result.isValid) {\n"
      "    // Continue your application flow.\n"
      "  }\n}\n// Keep raw fields out of logs.";
}
