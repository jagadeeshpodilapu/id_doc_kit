import 'package:flutter/services.dart';
import '../models/id_document_type.dart';
import 'id_doc_kit_formatter.dart';

/// Base class for ID formatters that handles cursor position preservation.
abstract class BaseIdInputFormatter extends TextInputFormatter {
  final IdDocumentType type;

  BaseIdInputFormatter(this.type);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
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
      selection: TextSelection.collapsed(offset: newOffset),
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

class AadhaarInputFormatter extends BaseIdInputFormatter {
  AadhaarInputFormatter() : super(IdDocumentType.aadhaar);
}

class PanInputFormatter extends BaseIdInputFormatter {
  PanInputFormatter() : super(IdDocumentType.pan);
}

class GstinInputFormatter extends BaseIdInputFormatter {
  GstinInputFormatter() : super(IdDocumentType.gstin);
}

class DlInputFormatter extends BaseIdInputFormatter {
  DlInputFormatter() : super(IdDocumentType.drivingLicense);
}

class VoterIdInputFormatter extends BaseIdInputFormatter {
  VoterIdInputFormatter() : super(IdDocumentType.voterId);
}

class PassportInputFormatter extends BaseIdInputFormatter {
  PassportInputFormatter() : super(IdDocumentType.passport);
}

class PincodeInputFormatter extends BaseIdInputFormatter {
  PincodeInputFormatter() : super(IdDocumentType.pinCode);
}

class PhoneInputFormatter extends BaseIdInputFormatter {
  PhoneInputFormatter() : super(IdDocumentType.phone);
}

class EmailInputFormatter extends BaseIdInputFormatter {
  EmailInputFormatter() : super(IdDocumentType.email);
}

/// A factory class to get the appropriate formatter for an ID type.
class IdInputFormatters {
  static final Map<IdDocumentType, TextInputFormatter> _cache = {};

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
