import 'package:id_doc_kit/id_doc_kit.dart';
import '../../shared/material.dart';
import '../../shared/document_catalog.dart';
import '../../shared/privacy.dart';

class PlaygroundModel extends ChangeNotifier {
  PlaygroundModel() {
    controller.addListener(_changed);
  }
  final controller = TextEditingController();
  IdDocumentType type = IdDocumentType.pan;
  bool automatic = false;
  bool formatting = false;
  IdDocumentResult? result;
  String? failure;
  String _lastText = '';

  void _changed() {
    if (controller.text == _lastText) return;
    _lastText = controller.text;
    validate();
  }

  void select(IdDocumentType value) {
    type = value;
    automatic = false;
    clear();
  }

  void setAutomatic(bool value) {
    automatic = value;
    formatting = false;
    validate();
  }

  void setFormatting(bool value) {
    if (value) controller.text = IdFormatter.format(type, controller.text);
    formatting = value;
    notifyListeners();
  }

  void loadSample({required bool valid}) {
    controller.text = valid
        ? DemoDocument.forType(type).sample
        : DemoDocument.forType(type).invalidSample;
    validate();
  }

  void clear() {
    controller.clear();
    result = null;
    failure = null;
    notifyListeners();
  }

  void validate() {
    result = null;
    failure = null;
    if (controller.text.trim().isNotEmpty) {
      try {
        result = automatic
            ? IdValidator.instance.validateAuto(controller.text)
            : IdValidator.instance.validate(type: type, value: controller.text);
      } catch (_) {
        failure = 'This input could not be processed. Clear it and try again.';
      }
    }
    notifyListeners();
  }

  String get code =>
      integrationCode(type, auto: automatic, widget: formatting && !automatic);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
