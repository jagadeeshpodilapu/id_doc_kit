## 1.2.0

- Updated the example application.
- Includes the validation, privacy, input handling, and documentation improvements listed under 1.1.0.

## 1.1.0

### Security & Privacy
- Redacted sensitive identifiers, metadata, and error details from validation result `toString()` output to prevent accidental exposure in logs.
- Preserved explicit access to validation result fields.

### Bug Fixes
- Fixed PIN input formatting exceptions and unexpected numeric input truncation.
- Improved GSTIN auto-detection accuracy.
- Fixed text controller ownership and lifecycle management.
- Fixed stale validation results in custom input fields.
- Improved text composition, selection, and range-edit handling.

### Improvements
- Improved validation messages to accurately communicate structural validity.
- Enhanced fallback validation hints and user feedback.
- Improved public API documentation.
- Corrected VID support documentation.
- Fixed the web demo deployment base path.

### Compatibility
- Maintained the Dart 3.9.2 minimum SDK requirement.
- Preserved compatibility with legacy Material APIs.
- Preserved existing validator error codes and permissive Driving Licence (DL) fallback behavior.
- Added compatibility CI for Flutter 3.35.4, 3.38.0, and 3.50.1.

### Testing & Reliability
- Added privacy and validation regression tests.
- Improved test coverage for input formatting and controller lifecycle management.
- Updated test expectations and synthetic fixtures to match existing validation contracts.
- Added behavioral smoke testing for the example application.
- Added automated compatibility checks, including tests and Flutter web builds.
## 1.0.0

### ✨ New Features

- **Real-time Input Formatters**: Introduced `IdInputFormatters` for all document types (Aadhaar, PAN, GSTIN, DL, Voter ID, Passport, PIN, Phone, Email). These provide intelligent live formatting (like `1234 5678 9012` for Aadhaar) with cursor position preservation.
- **Advanced Metadata Extraction**: 
    - PAN validator now extracts `holderType` (Individual, Company, Trust, etc.) and `holderTypeCode` into the metadata map.
    - GSTIN and Driving License now expose `stateName` derived from state codes.
- **Smart ID Auto-Detection**: Enhanced `IdValidator.instance.validateAuto()` to intelligently guess and validate the document type from a raw string.
- **GSTIN Checksum Validation**: Added Luhn Mod 36 checksum verification for GSTIN, ensuring mathematically valid IDs.

### 🛠 UI Enhancements

- **Optimized `IdTextField`**: 
    - Automatically applies correct `TextInputFormatter` based on document type.
    - Integrated smart keyboard triggers: `number` for Aadhaar/Phone/PIN, and `emailAddress` for Email.
    - Intelligent `textCapitalization` for alphanumeric IDs like PAN/GSTIN/DL.
    - Disabled autocorrect and suggestions for all ID fields to prevent OS keyboard interference.
- **Improved `IdField`**: The builder pattern widget now fully supports auto-formatting and intelligent cursor offset preservation.

### 🧪 Improvements & Documentation

- **Robust Example App**: Overhauled the example project with a modern UI, auto-detection demo, metadata visualization, and completion status tracking.
- **CI/CD Improvements**: Optimized GitHub Actions workflows for web deployment and automated publishing.
- **Documentation**: Comprehensive update to `README.md` including confidence score guides and metadata usage.

---

## 0.0.10

### Added

- `confidence` score (`0.0 – 1.0`) for all validation results to indicate structural certainty
- `meta` field in `IdDocumentResult` for parsed and derived document details
- Risk-aware Driving License validation with strict and fallback modes
- Structured metadata for Driving License (state, RTO, year, serial, legacy/fallback flags)

### Improved

- Consistent normalization across all validators
- Transparency in Driving License validation outcomes
- Enterprise-friendly validation workflows for KYC and onboarding workflows
