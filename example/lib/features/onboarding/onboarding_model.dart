import 'package:id_doc_kit/id_doc_kit.dart';
import '../../shared/material.dart';
import '../../shared/document_catalog.dart';
import '../../shared/privacy.dart';

const onboardingTypes = <String, IdDocumentType>{
  'pan': IdDocumentType.pan,
  'gstin': IdDocumentType.gstin,
  'email': IdDocumentType.email,
  'phone': IdDocumentType.phone,
};

class OnboardingModel extends ChangeNotifier {
  OnboardingModel() {
    for (final c in fields.values) {
      c.addListener(_changed);
    }
  }
  final fields = <String, TextEditingController>{
    for (final key in ['name', 'pan', 'gstin', 'email', 'phone'])
      key: TextEditingController(),
  };
  String stateCode = '36';
  bool reviewed = false;
  bool _batching = false;
  Map<String, Object?>? summary;

  void _changed() {
    if (_batching) return;
    summary = null;
    notifyListeners();
  }

  IdDocumentResult? resultFor(String key) {
    final type = onboardingTypes[key];
    if (type == null || fields[key]!.text.trim().isEmpty) return null;
    try {
      return IdValidator.instance.validate(
        type: type,
        value: fields[key]!.text,
      );
    } catch (_) {
      return null;
    }
  }

  Map<String, String> get errors {
    final errors = <String, String>{};
    if (fields['name']!.text.trim().length < 2) {
      errors['name'] = 'Enter a business name with at least two characters.';
    }
    for (final key in onboardingTypes.keys) {
      final value = fields[key]!.text.trim();
      final result = resultFor(key);
      if (value.isEmpty) {
        errors[key] = 'This field is required.';
      } else if (result == null) {
        errors[key] = 'This input could not be processed. Please try again.';
      } else if (!result.isValid) {
        errors[key] = safeError(result);
      }
    }
    final gst = resultFor('gstin');
    final pan = resultFor('pan');
    if (gst?.isValid == true) {
      if (gst!.metadata?['stateCode'] != stateCode) {
        errors['state'] =
            'GSTIN state does not match ${demoStates[stateCode]}. Telangana uses code 36.';
      }
      if (pan?.isValid == true &&
          gst.metadata?['pan'] != pan!.normalizedValue) {
        errors['gstin'] = 'GSTIN embeds a different PAN. Check both fields.';
      }
    }
    return errors;
  }

  String? visibleError(String key) =>
      reviewed || (fields[key]?.text.isNotEmpty ?? false) || key == 'state'
      ? errors[key]
      : null;
  double get progress => (6 - errors.length) / 6;
  void chooseState(String? value) {
    if (value == null) return;
    stateCode = value;
    _changed();
  }

  void fillDemo({bool mismatch = false}) {
    _batching = true;
    fields['name']!.text = 'Northstar Demo Studio';
    fields['pan']!.text = DemoDocument.forType(IdDocumentType.pan).sample;
    fields['gstin']!.text = mismatch
        ? DemoDocument.forType(IdDocumentType.gstin).sample
        : telanganaGstin;
    fields['email']!.text = 'team@example.test';
    fields['phone']!.text = DemoDocument.forType(IdDocumentType.phone).sample;
    stateCode = '36';
    reviewed = mismatch;
    summary = null;
    _batching = false;
    notifyListeners();
  }

  bool review() {
    reviewed = true;
    summary = null;
    if (errors.isEmpty) {
      summary = {
        'businessName': '[provided; redacted]',
        'state': demoStates[stateCode],
        for (final key in onboardingTypes.keys)
          key: maskValue(resultFor(key)?.normalizedValue),
        'status': 'Local format checks passed',
        'submitted': false,
      };
    }
    notifyListeners();
    return summary != null;
  }

  void reset() {
    _batching = true;
    for (final c in fields.values) {
      c.clear();
    }
    stateCode = '36';
    reviewed = false;
    summary = null;
    _batching = false;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final c in fields.values) {
      c.dispose();
    }
    super.dispose();
  }
}
