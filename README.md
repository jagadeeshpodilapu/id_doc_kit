# id_doc_kit

Local validation and Flutter input helpers for Indian identifiers. Build onboarding
forms with structured results, automatic input formatting, and reusable fields.

[Live demo](https://jagadeeshpodilapu.github.io/id_doc_kit/) ·
[Example app](example/README.md) ·
[API reference](https://pub.dev/documentation/id_doc_kit/latest/) ·
[Changelog](CHANGELOG.md) ·
[Report an issue](https://github.com/jagadeeshpodilapu/id_doc_kit/issues)

> **Format validation is not identity verification.** This package runs local
> structural checks. It does not contact government databases or establish
> document issuance, ownership, authenticity, or validity dates.

## Why use it?

- **Nine identifier types** behind one validation API.
- **Structured results** with normalized values, error codes, metadata, and
  deterministic structural confidence.
- **Flutter integration** through `IdTextField`, `IdField`, form validators,
  and standalone input formatters.
- **Local processing** with no network calls in the validation code.
- **Redacted diagnostics** that keep identifier values out of result strings.

This README describes the current repository source. The hosted demo and API
reference can reflect an earlier published version until the next release.

## Install

```sh
flutter pub add id_doc_kit
```

**Requirements:** Flutter **3.35.4 or later**, Dart **3.9.2 or later within Dart 3**.
The package depends on the Flutter SDK; it is not a standalone pure Dart package.

## Quick start

```dart
import 'package:id_doc_kit/id_doc_kit.dart';

IdDocumentResult validatePan(String input) {
  return IdValidator.instance.validate(
    type: IdDocumentType.pan,
    value: input,
  );
}

void main() {
  // Fictional structural fixture. Do not use real IDs in examples or tests.
  final result = validatePan(' abcpd1234f ');

  assert(result.isValid);
  assert(result.normalizedValue == 'ABCPD1234F');
  assert(result.metadata?['holderType'] == 'Individual');
}
```

Select the expected document type whenever your form already knows it. A passing
result confirms only the rules implemented for that type; it is not permission
to treat an applicant as verified.

## Supported identifiers

| Identifier | `IdDocumentType` | Current checks and useful metadata |
| --- | --- | --- |
| Aadhaar | `aadhaar` | 12-digit UID and Verhoeff checksum; `last4`. **16-digit VID is not supported.** |
| PAN | `pan` | Five letters, four digits, one letter; holder-type lookup and parsed segments |
| GSTIN | `gstin` | 15-character structure, state-code range and checksum; state, embedded PAN and entity |
| Driving license | `drivingLicense` | State/RTO/year/serial parsing with legacy handling and a permissive fallback |
| Voter ID | `voterId` | Two or three letters followed by seven digits |
| Passport | `passport` | Accepted letter prefix followed by seven digits |
| PIN code | `pinCode` | Six digits, first digit nonzero; no postal-directory lookup |
| Phone | `phone` | Indian mobile format, ten digits beginning with 6–9; country/trunk-prefix normalization |
| Email | `email` | Practical email syntax; lowercase normalization and domain extraction |

Normalization is type-specific. Some validators strip spaces or other
non-digit characters, so they are not strict raw-input filters. PAN holder-type
metadata can be `Unknown` without making the structural result invalid. A
checksum match does not establish that an identifier was actually issued.

### Driving-license fallback

The public facade can accept a structurally matching driving license even when
its state is unrecognized. Fallback results have:

- `isValid == true`
- `confidence == 0.6`
- `metadata?['isFallback'] == true`
- `errorCode == null`

Inspect the fallback flag when your application needs to distinguish these
results. Confidence is a deterministic structural score, not a probability of
identity, and even a score of `1.0` is not authoritative verification.

## Choose an integration style

### 1. A ready-made form field

`IdTextField` supplies a type-appropriate keyboard, capitalization, formatting,
and local form validation. Place it inside your application's Material context.

```dart
// Legacy Material is retained for compatibility across supported Flutter SDKs.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:id_doc_kit/id_doc_kit.dart';

Widget buildPanField() => const IdTextField(
  type: IdDocumentType.pan,
  decoration: InputDecoration(labelText: 'PAN'),
  autoFormat: true,
  autovalidateMode: AutovalidateMode.onUserInteraction,
);
```

Use `onChanged` for the formatted text and `onValidationChanged` for validity
changes caused by controller edits. Initial text does not trigger the validity
callback. Optional fields can set `allowEmpty: true`.

### 2. Your own TextFormField

Use the public form validator and formatter with an existing field:

```dart
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:id_doc_kit/id_doc_kit.dart';

Widget buildOptionalPanField() => TextFormField(
  decoration: const InputDecoration(labelText: 'PAN (optional)'),
  inputFormatters: [IdInputFormatters.getFormatter(IdDocumentType.pan)],
  validator: idFormFieldValidator(
    IdDocumentType.pan,
    allowEmpty: true,
    autoFormat: true,
  ),
);
```

`idFormFieldValidator` also accepts `requiredMessage`, `autoTrim`, and an
`errorBuilder`. Returning null from a custom `errorBuilder` suppresses the form
error, so use that behavior deliberately.

### 3. A custom UI builder

`IdField` owns validation state and passes a controller and the latest result to
your builder. Here, an empty optional field has a null result.

```dart
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:id_doc_kit/id_doc_kit.dart';

Widget buildEmailField() => IdField(
  type: IdDocumentType.email,
  allowEmpty: true,
  builder: (context, controller, result) => TextField(
    controller: controller,
    keyboardType: TextInputType.emailAddress,
    decoration: InputDecoration(
      labelText: 'Email',
      errorText: result != null && !result.isValid
          ? result.friendlyMessage
          : null,
    ),
  ),
);
```

A controller you supply remains yours to dispose. `IdField.initialValue` is used
only when no controller is supplied. Its builder receives raw validation results;
the form-error `errorBuilder` callback is not applied by `IdField`.

## Formatting without a field widget

Use `IdFormatter` for a string or `IdInputFormatters` for interactive edits:

```dart
import 'package:flutter/services.dart';
import 'package:id_doc_kit/id_doc_kit.dart';

String formatAadhaarForDisplay(String input) =>
    IdFormatter.format(IdDocumentType.aadhaar, input);

TextInputFormatter panInputFormatter() =>
    IdInputFormatters.getFormatter(IdDocumentType.pan);
```

Aadhaar formatting groups digits by four; PAN/GSTIN formatting uppercases and
removes spaces. Numeric formatters retain excess digits so validation can reject
an overlong value. Standalone input formatters preserve selection ranges and
leave active IME composition untouched.

Formatting is cleanup, not validation. It can remove characters, and its output
is not guaranteed to be a valid identifier. To inspect input without the field
helper's formatting, disable `autoFormat`; core validators still perform their
own type-specific normalization.

## Automatic type detection

```dart
import 'package:id_doc_kit/id_doc_kit.dart';

IdDocumentResult detectDocument(String input) =>
    IdValidator.instance.validateAuto(input);
```

Detection attempts **Aadhaar → PAN → GSTIN → driving license**. It does not infer
voter IDs, passports, PIN codes, phone numbers, or email addresses. Unknown input
returns `isValid: false` and `errorCode: 'UNKNOWN_TYPE'`; its result type remains
`drivingLicense` for compatibility. Do not infer a successful detection from
`result.type` alone.

## Results, errors, and metadata

| Field | Meaning |
| --- | --- |
| `type` | Document type used for validation |
| `isValid` | Whether the value passed the local rules |
| `rawValue` | Input supplied to the core validator |
| `normalizedValue` | Normalized value on success; normally null on failure |
| `errorCode` | Type-specific failure code; normally null on success |
| `errorMessage` | Technical failure explanation |
| `confidence` | Deterministic structural score from 0 to 1 |
| `metadata` | Nullable map of type-specific details |

When a UI helper formats or trims input first, the core validator receives that
transformed input. Keep an original value separately if your application needs
it for a specific purpose.

Examples of current error codes include `PAN_INVALID`, `AADHAAR_INVALID_FORMAT`,
`AADHAAR_CHECKSUM_INVALID`, `GST_INVALID_LENGTH`, and `GST_CHECKSUM_INVALID`.
Other validators use codes such as `REQUIRED` and `INVALID_FORMAT`. Codes are not
uniformly prefixed across document types. `result.friendlyMessage` provides an
English UI message; it does not perform additional validation.

Useful metadata keys include:

| Type | Keys |
| --- | --- |
| PAN | `holderType`, `holderTypeCode`, `prefix`, `number`, `suffix` |
| GSTIN | `stateCode`, `stateName`, `pan`, `entity`, `checksum` |
| Driving license | `stateCode`, `stateName`, `rto`, `year`, `serial`, `isLegacy`, `isFallback`; fallback results omit unavailable keys |
| Aadhaar | `last4` |
| Email | `domain` |
| Phone, PIN, passport, voter ID | `country` |

Treat metadata as optional. Cross-field checks, such as comparing an entered PAN
with a GSTIN's embedded PAN or comparing its state with a selected business state,
are application responsibilities. The example app demonstrates them without
adding APIs to the core package.

## Privacy and logging

`IdDocumentResult.toString()` retains type, validity, and confidence while
redacting raw values, normalized values, metadata, error codes, and error text.
Free-form errors and nested metadata can contain identifiers, so they are
redacted as well.

Explicit fields remain accessible and are **not** automatically masked or
encrypted. Avoid logging those fields, controllers, or application-created maps
containing them. The core does not transmit input; your application remains
responsible for storage, telemetry, screenshots, and retention.

The example implements masked result cards and sanitized summaries in its own
UI layer. These helpers are not additional public masking APIs in `id_doc_kit`.
Use fictional inputs in tests, demos, and issue reports.

## Developer playground

![Responsive validation playground](example/docs/screenshots/playground-1440.png)

The redesigned example includes:

- **Explore:** searchable cards for all nine types and an installation command.
- **Playground:** live validation, valid/invalid fictional samples, supported
  auto-detection, a real formatter demo, masked results, sanitized JSON, and
  integration-code copying.
- **Onboarding:** a fictional business form with inline errors, PAN/GSTIN and
  GSTIN/state comparisons, reset, and a redacted local review. Nothing is submitted.

It adapts to mobile, tablet, and desktop/web layouts, supports light/dark themes,
and retains input across navigation and resizing. The hosted demo reflects the
last deployment; run the example for the latest source:

```sh
flutter pub get
cd example
flutter pub get
flutter run -d chrome
```

See the [example guide](example/README.md),
[before/after gallery](example/docs/screenshots/README.md), and
[verification notes](example/docs/verification.md).

## Contributing and checks

From the repository root:

```sh
flutter pub get
flutter analyze --fatal-infos
dart format --output=none --set-exit-if-changed .
flutter test --coverage
cd example
flutter pub get
flutter test
flutter build web --release --base-href /id_doc_kit/
```

The current local checks recorded **49 package tests** and **28 example tests**
passing on Flutter 3.35.4 and 3.50.1. Seven example screenshot captures are opt-in
and skipped in the normal suite. The example tests exercise the three screens
at 360, 393, 744, 1024, and 1440 logical pixels in light and dark themes.

The [CI workflow](.github/workflows/publish.yaml) runs analysis, formatting,
package/example tests, and web builds across its Flutter matrix. Tagged
publishing depends on that CI job. Passing local tests is not a claim of a
successful hosted release or a measured pub.dev score.

For a bug report, include your Flutter version, the selected document type,
expected behavior, and a minimal **fictional** input. Do not include real IDs.

## License and support

Released under the [MIT License](LICENSE).

If the package helps your work, you can
[support its development](https://buymeacoffee.com/jagadeesh).
