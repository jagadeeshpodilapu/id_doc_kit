import '../models/id_document_result.dart';
import '../models/id_document_type.dart';
import '../utility/gstin_utils.dart';
import '../utility/indian_states.dart';
import 'base_validator.dart';

class GstinValidator extends BaseIdValidator {
  @override
  IdDocumentType get type => IdDocumentType.gstin;

  @override
  IdDocumentResult validate(String input) {
    final raw = input;

    var normalized = normalize(input).toUpperCase();
    normalized = normalized.replaceAll(RegExp(r'\s+'), '');

    // Basic length check
    if (normalized.length != 15) {
      return failure(
        raw,
        errorCode: 'GST_INVALID_LENGTH',
        errorMessage: 'GSTIN must be exactly 15 characters.',
      );
    }

    // GSTIN structure:
    // 01–38 (state code) + PAN + entity + Z + checksum
    final regex = RegExp(
      r'^'
      r'([0][1-9]|[1-2][0-9]|3[0-8])' // State code (01-38)
      r'([A-Z]{5}[0-9]{4}[A-Z])' // PAN
      r'([0-9A-Z])' // Entity
      r'Z' // Default Z
      r'([0-9A-Z])' // Checksum
      r'$',
    );

    final match = regex.firstMatch(normalized);
    if (match == null) {
      return failure(
        raw,
        errorCode: 'GST_INVALID_FORMAT',
        errorMessage: 'GSTIN format is invalid.',
      );
    }

    // Extract meta information
    final stateCode = match.group(1)!;
    final pan = match.group(2)!;
    final entity = match.group(3)!;
    final checksum = match.group(4)!;

    // Validate Checksum (Luhn Mod 36)
    final isChecksumValid = GstinUtils.validateChecksum(normalized);
    if (!isChecksumValid) {
      return failure(
        raw,
        errorCode: 'GST_CHECKSUM_INVALID',
        errorMessage: 'Invalid GSTIN checksum.',
      );
    }

    final stateName = IndianStates.getGstStateName(stateCode);

    return success(
      raw,
      normalizedValue: normalized,
      confidence: 1.0,
      meta: {
        'stateCode': stateCode,
        'stateName': stateName ?? 'Unknown',
        'pan': pan,
        'entity': entity,
        'checksum': checksum,
      },
    );
  }
}
