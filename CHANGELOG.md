## 1.0.0

### ✨ New Features

- **Real-time Input Formatters**: Introduced `IdInputFormatters` for all document types (Aadhaar, PAN, GSTIN, DL, Voter ID, Passport, PIN, Phone, Email). These provide intelligent live formatting (like `1234 5678 9012` for Aadhaar) with cursor position preservation.
- **Advanced Metadata Extraction**: 
    - PAN validator now extracts `holderType` (Individual, Company, Trust, etc.) and `holderTypeCode` into the metadata map.
    - GSTIN and Driving License now expose `stateName` derived from state codes.
- **Smart ID Auto-Detection**: Enhanced `IdValidator.instance.validateAuto()` to intelligently guess and validate the document type from a raw string.

### 🛠 UI Enhancements

- **Optimized `IdTextField`**: 
    - Automatically applies correct `TextInputFormatter` based on document type.
    - Integrated smart keyboard triggers: `number` for Aadhaar/Phone/PIN, and `textCapitalization` for alphanumeric IDs like PAN/GSTIN.
    - Disabled autocorrect and suggestions for all ID fields to prevent OS keyboard interference.
- **Improved `IdField`**: The builder pattern widget now fully supports auto-formatting and intelligent cursor offset preservation.

### 🧪 Improvements & Documentation

- **Robust Example App**: Refactored the example project to showcase production-ready patterns, including metadata visualization and completion status tracking.
- **Documentation**: Overhauled `README.md` with detailed sections on confidence scores, metadata extraction, and input formatting logic.
- **Instance Caching**: Formatters are now cached internally to improve UI performance.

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

---

## 0.0.8 - DL Improvements

### Added

- `IdFormatter` — UI-friendly formatting helpers for PAN, Aadhaar, GSTIN, Driving License, Voter ID, Passport, PIN, Phone, Email.
- `autoFormat` option (default `true`) for `IdTextField` and `IdField` to format user input live.
- `idFormFieldValidator(..., autoFormat: true)` option to format before validation.

### Changed

- `IdTextField` / `IdField` updated to apply formatting + validation consistently (UI shows formatted text and friendly messages).
- README updated with formatter and autoFormat usage notes.
- Tests added for formatter behavior and key DL cases.

---

## 0.0.6 - KYC Essentials

### Added

- PIN code validator (India)
- Phone number validator (India)
- Email validator
- Tests for new validators
- README updated with examples and demo link

---

## 0.0.4

### ✨ New Features

- Added **Voter ID (EPIC)** validation
- Added **Indian Passport** validation

### 🛠 Enhancements

- Updated `IdDocumentType` and `IdValidator` to support new document types.
- Improved README with updated examples and supported document list.

---

## 0.0.3

### ✨ New Features

- Added **GSTIN validation** (basic structure + state code check).
- Introduced a **flexible ID field system**:
  - `idFormFieldValidator` for custom `TextFormField`.
  - New `IdField` builder for fully custom UI.

---

## 0.0.2

### Changed

- Minor internal refactors and clean-up.

---

## 0.0.1 - Initial Release

### Added

- Initial support for Aadhaar, PAN, and Driving License validation.
- Core `IdValidator` API.
- Basic `IdTextField` widget.
