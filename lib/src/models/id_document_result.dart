import 'id_document_type.dart';

/// Outcome of local format/structure validation, not proof of identity.
///
/// [rawValue], [normalizedValue], and [metadata] may contain personal data.
/// [toString] redacts input, metadata, and free-text errors. Explicit field access
/// still returns the original data; avoid logging those fields in production.
class IdDocumentResult {
  /// Document type used for validation.
  final IdDocumentType type;

  /// Original input supplied to the core validator, before normalization.
  final String rawValue;

  /// Whether the input passes the local rules for this type.
  final bool isValid;

  /// Normalized value on success; normally null on failure.
  final String? normalizedValue;

  /// Machine-readable failure code; normally null on success.
  final String? errorCode;

  /// Technical failure explanation; normally null on success.
  final String? errorMessage;

  /// Deterministic structural confidence from 0 to 1, not a probability of identity.
  final double confidence;

  /// Type-specific details; values may include identifiers and may be null.
  /// PAN: holderType/code, prefix, number, suffix. GSTIN: stateCode/name, pan,
  /// entity, checksum. DL: stateCode/name, rto, year, serial, isLegacy, isFallback
  /// (fallback results omit unavailable keys). Aadhaar: last4.
  /// Phone/PIN/passport/voter ID: country. Email: domain.
  final Map<String, dynamic>? metadata;

  /// Creates a result. Callers constructing one must supply consistent fields.
  const IdDocumentResult({
    required this.type,
    required this.rawValue,
    required this.isValid,
    this.normalizedValue,
    this.errorCode,
    this.errorMessage,
    this.confidence = 0.0,
    this.metadata,
  });

  /// Returns diagnostic status without identifier values or caller-supplied text.
  ///
  /// Metadata and errors are redacted too: custom values can echo identifiers.
  /// Access fields explicitly when the original data is needed.
  @override
  String toString() {
    return 'IdDocumentResult(type: $type, isValid: $isValid, '
        'confidence: $confidence, rawValue: [REDACTED], '
        'normalizedValue: [REDACTED], errorCode: [REDACTED], '
        'errorMessage: [REDACTED], metadata: [REDACTED])';
  }
}
