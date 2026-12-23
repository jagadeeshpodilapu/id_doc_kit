import 'package:flutter/services.dart';
import '../models/id_document_type.dart';
import 'id_doc_kit_formatter.dart';

/// Base class for ID formatters that handles cursor position preservation.
abstract class BaseIdInputFormatter extends TextInputFormatter {
  /// Identifier format applied to edits.
  final IdDocumentType type;

  /// Creates a formatter for [type]. Active IME composition is left untouched.
  BaseIdInputFormatter(this.type);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!newValue.composing.isCollapsed || newValue.text.isEmpty) {
      return newValue;
    }

    final formatted = IdFormatter.format(type, newValue.text);

    if (formatted == newValue.text) {
      return newValue;
    }

    final newOffset = preserveCursorOffset(
      oldText: newValue.text,
      newText: formatted,
      oldOffset: newValue.selection.baseOffset,
    );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection(
        baseOffset: newOffset,
        extentOffset: preserveCursorOffset(
          oldText: newValue.text,
          newText: formatted,
          oldOffset: newValue.selection.extentOffset,
        ),
        affinity: newValue.selection.affinity,
        isDirectional: newValue.selection.isDirectional,
      ),
    );
  }

  /// Static helper to calculate new cursor position when formatting text.
  static int preserveCursorOffset({
    required String oldText,
    required String newText,
    required int oldOffset,
  }) {
    if (oldOffset >= oldText.length) {
      return newText.length;
    }

    // Count alphanumeric characters before the cursor
    final oldPrefix = oldText.substring(0, oldOffset.clamp(0, oldText.length));
    final alphanumericCount = oldPrefix
        .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
        .length;

    int count = 0;
    int i = 0;
    for (; i < newText.length && count < alphanumericCount; i++) {
      if (RegExp(r'[A-Za-z0-9]').hasMatch(newText[i])) {
        count++;
      }
    }
    return i.clamp(0, newText.length);
  }
}

/// Applies Aadhaar display normalization while preserving selection.
class AadhaarInputFormatter extends BaseIdInputFormatter {
  /// Creates a Aadhaar input formatter.
  AadhaarInputFormatter() : super(IdDocumentType.aadhaar);
}

/// Applies Pan display normalization while preserving selection.
class PanInputFormatter extends BaseIdInputFormatter {
  /// Creates a Pan input formatter.
  PanInputFormatter() : super(IdDocumentType.pan);
}

/// Applies Gstin display normalization while preserving selection.
class GstinInputFormatter extends BaseIdInputFormatter {
  /// Creates a Gstin input formatter.
  GstinInputFormatter() : super(IdDocumentType.gstin);
}

/// Applies Dl display normalization while preserving selection.
class DlInputFormatter extends BaseIdInputFormatter {
  /// Creates a Dl input formatter.
  DlInputFormatter() : super(IdDocumentType.drivingLicense);
}

/// Applies VoterId display normalization while preserving selection.
class VoterIdInputFormatter extends BaseIdInputFormatter {
  /// Creates a VoterId input formatter.
  VoterIdInputFormatter() : super(IdDocumentType.voterId);
}

/// Applies Passport display normalization while preserving selection.
class PassportInputFormatter extends BaseIdInputFormatter {
  /// Creates a Passport input formatter.
  PassportInputFormatter() : super(IdDocumentType.passport);
}

/// Applies Pincode display normalization while preserving selection.
class PincodeInputFormatter extends BaseIdInputFormatter {
  /// Creates a Pincode input formatter.
  PincodeInputFormatter() : super(IdDocumentType.pinCode);
}

/// Applies Phone display normalization while preserving selection.
class PhoneInputFormatter extends BaseIdInputFormatter {
  /// Creates a Phone input formatter.
  PhoneInputFormatter() : super(IdDocumentType.phone);
}

/// Applies Email display normalization while preserving selection.
class EmailInputFormatter extends BaseIdInputFormatter {
  /// Creates a Email input formatter.
  EmailInputFormatter() : super(IdDocumentType.email);
}

/// A factory class to get the appropriate formatter for an ID type.
class IdInputFormatters {
  static final Map<IdDocumentType, TextInputFormatter> _cache = {};

  /// Returns a shared stateless formatter for [type].
  static TextInputFormatter getFormatter(IdDocumentType type) {
    return _cache.putIfAbsent(type, () {
      return switch (type) {
        IdDocumentType.aadhaar => AadhaarInputFormatter(),
        IdDocumentType.pan => PanInputFormatter(),
        IdDocumentType.drivingLicense => DlInputFormatter(),
        IdDocumentType.gstin => GstinInputFormatter(),
        IdDocumentType.voterId => VoterIdInputFormatter(),
        IdDocumentType.passport => PassportInputFormatter(),
        IdDocumentType.pinCode => PincodeInputFormatter(),
        IdDocumentType.phone => PhoneInputFormatter(),
        IdDocumentType.email => EmailInputFormatter(),
      };
    });
  }
}
