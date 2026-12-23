# id_doc_kit · Developer showcase

A responsive Flutter example for exploring Indian identifier validation, testing
fictional inputs, and copying an integration snippet. Every validation result is
produced by the local package through its public API.

![Desktop validation playground](docs/screenshots/playground-1440.png)

## Start in under a minute

From the repository root:

```sh
flutter pub get
cd example
flutter pub get
flutter run -d chrome
```

1. Choose **Explore** to browse all nine supported identifier types.
2. Open **Playground**, load a valid or invalid fictional sample, and inspect the result.
3. Copy the generated Dart snippet. It contains placeholders, never entered values.

Use an installed simulator or device with `flutter run -d <device-id>` for mobile.
The example retains legacy Material imports to match the package's widget API
on Flutter 3.35.4 and 3.50.1. It does not migrate the package to `material_ui`.

## Three connected experiences

| Screen | What it demonstrates |
| --- | --- |
| **Explore** | Searchable, categorized cards for Aadhaar, PAN, GSTIN, DL, voter ID, passport, PIN, email and phone; installation command and resource links |
| **Playground** | Live and explicit validation; valid/invalid samples; auto-detection for Aadhaar/PAN/GSTIN/DL; real `IdTextField` formatting; masked results; sanitized JSON; syntax-styled code with copy feedback |
| **Onboarding** | A fictional business form, inline errors, completion progress, PAN/GSTIN consistency, GSTIN/state comparison, reset and a redacted local review summary |

**Try the mismatch:** open Onboarding and choose **Show state mismatch**. This
loads a structurally valid fictional GSTIN with Karnataka code `29` while
Telangana (`36`) is selected. Changing the state to Karnataka resolves the state
comparison. The comparison is application logic in the example, not a new core
package validator. The form offers a curated set of six demo states.

## Responsive layout and accessibility

- Below 600 logical pixels: bottom navigation and stacked panels.
- 600–1023: navigation rail and adaptive document/form layouts.
- 1024 and above: persistent sidebar and compact top bar; the Playground uses
  two columns when the content itself has at least 800 logical pixels.
- Inputs, selected document, search and active screen remain in memory across
  navigation, resizing and theme changes.
- Light/dark themes share centralized colors, typography, spacing and radius tokens.
- Material controls provide focus indicators, keyboard traversal and labeled
  actions. Focus movement, accessible touch targets and text contrast have
  focused automated coverage; this is not a comprehensive accessibility audit.

## Privacy boundaries

Use fictional data. The application has no backend, storage, telemetry, upload or
OCR flow. Entered values remain in memory until cleared, reset or the app closes.
External links open only their static resource URLs; no entered data is attached.

- Result cards and JSON mask normalized identifiers; emails are fully redacted.
- Identifier-bearing metadata is omitted. Only descriptive metadata is displayed.
- Error explanations come from fixed, safe messages rather than echoed input.
- Code snippets always contain placeholders.
- Review summaries redact the business name and mask identifiers. They are never submitted.
- The application does not log IDs or result objects.

`isValid` and confidence describe local structural checks. They do **not** prove
identity, document issuance, ownership or authenticity. Driving-license fallback
acceptance is explicitly called out. Aadhaar supports the 12-digit UID, not VID.

## Code map

| Location | Responsibility |
| --- | --- |
| `lib/main.dart` | Entry point; exports the existing example app class |
| `lib/app/` | Adaptive navigation, app lifetime, theme selection and shared feature models |
| `lib/theme/` | Central design tokens and Material themes |
| `lib/shared/` | Cards, badges, code/copy/link components, synthetic fixtures, masking and sanitization |
| `lib/features/explore/` | Search and categorized document discovery |
| `lib/features/playground/` | Input/result state and validation playground |
| `lib/features/onboarding/` | Business-form state, cross-field comparisons and local review |
| `test/` | Model, privacy, responsive, interaction, accessibility and opt-in screenshot tests |

`url_launcher` is the only new example dependency and handles external resource
links. No state-management framework or core package dependency was added.

## Verify

From `example/`:

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
flutter build web --release --base-href /id_doc_kit/
```

The base path matches the existing GitHub Pages workflow. The web entry point
retains `<base href="$FLUTTER_BASE_HREF">`, so a local root deployment can use a
different build-time base path. Neither deployment nor publishing is part of this redesign.

The default suite has **28 passing tests** and **7 skipped screenshot captures**.
It exercises all nine valid/invalid fixture pairs, reset, supported auto-detection,
unknown input, sanitization, state/PAN mismatch, navigation, clipboard feedback,
JSON expansion, focus movement and resize persistence. All three screens are
exercised at **360, 393, 744, 1024 and 1440** in both light and dark themes.

See the [verification record](docs/verification.md) for actual SDK/build results
and limitations. See [before/after screenshots](docs/screenshots/README.md) for
mobile, desktop and dark-theme captures.
