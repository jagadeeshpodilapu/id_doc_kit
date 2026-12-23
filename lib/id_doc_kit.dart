/// Local structural validation and Flutter fields for Indian identifiers.
///
/// Import this library to use [IdValidator], [IdDocumentResult], [IdTextField],
/// and [IdField]. No network requests or government database verification occur.
/// Results can contain personal data; avoid logging raw results.
library;

export 'src/models/id_document_type.dart';
export 'src/models/id_document_result.dart';
export 'src/validators/id_validator.dart';
export 'src/widgets/id_fields.dart';
export 'src/utility/id_doc_kit_ui_extension.dart';
export 'src/utility/id_doc_kit_formatter.dart';
export 'src/utility/id_input_formatters.dart';
