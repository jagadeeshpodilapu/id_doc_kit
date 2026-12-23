import '../models/id_document_type.dart';
import '../models/id_document_result.dart';
import 'aadhaar_validator.dart';
import 'email_validator.dart';
import 'pan_validator.dart';
import 'dl_validator.dart';
import 'gstin_validator.dart';
import 'phone_validator.dart';
import 'pincode_validator.dart';
import 'voter_id_validator.dart';
import 'passport_validator.dart';

/// Validates document structure locally without contacting identity services.
class IdValidator {
  IdValidator._internal();

  /// Shared stateless validator facade.
  static final IdValidator instance = IdValidator._internal();

  final _aadhaar = AadhaarValidator();
  final _pan = PanValidator();
  final _dl = DrivingLicenseValidator();
  final _gstin = GstinValidator();
  final _voterId = VoterIdValidator();
  final _passport = PassportValidator();
  final _pin = PinCodeValidator();
  final _phone = PhoneValidator();
  final _email = EmailValidator();

  /// Validates [value] as [type], preserving the original input in the result.
  ///
  /// Normalization and error codes depend on the document type. A successful
  /// result confirms local structure only, never ownership or issuance.
  IdDocumentResult validate({
    required IdDocumentType type,
    required String value,
  }) {
    switch (type) {
      case IdDocumentType.aadhaar:
        return _aadhaar.validate(value);
      case IdDocumentType.pan:
        return _pan.validate(value);
      case IdDocumentType.drivingLicense:
        return _dl.validate(value);
      case IdDocumentType.gstin:
        return _gstin.validate(value);
      case IdDocumentType.voterId:
        return _voterId.validate(value);
      case IdDocumentType.passport:
        return _passport.validate(value);
      case IdDocumentType.pinCode:
        return _pin.validate(value);
      case IdDocumentType.phone:
        return _phone.validate(value);
      case IdDocumentType.email:
        return _email.validate(value);
    }
  }

  /// Tries Aadhaar, PAN, GSTIN, then driving-license validation in that order.
  ///
  /// Other types are not inferred. Unknown input returns `UNKNOWN_TYPE` with
  /// a driving-license type for compatibility. Prefer [validate] when known.
  IdDocumentResult validateAuto(String value) {
    final cleaned = value.replaceAll(RegExp(r'\s+'), '').toUpperCase();

    if (RegExp(r'^\d{12}$').hasMatch(cleaned)) {
      return validate(type: IdDocumentType.aadhaar, value: value);
    } else if (RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(cleaned)) {
      return validate(type: IdDocumentType.pan, value: value);
    } else if (RegExp(
      r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][0-9A-Z]Z[0-9A-Z]$',
    ).hasMatch(cleaned)) {
      return validate(type: IdDocumentType.gstin, value: value);
    } else {
      // Try DL as a last attempt
      final dlResult = validate(
        type: IdDocumentType.drivingLicense,
        value: value,
      );
      if (dlResult.isValid) return dlResult;

      return IdDocumentResult(
        type: IdDocumentType.drivingLicense,
        rawValue: value,
        isValid: false,
        errorCode: 'UNKNOWN_TYPE',
        errorMessage: 'Could not determine document type from input.',
      );
    }
  }
}
