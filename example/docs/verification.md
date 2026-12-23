# Redesign verification

[Example guide](../README.md) · [Screenshots](screenshots/README.md)

Recorded 22 December 2026. This record covers the redesigned example, not a new
package release. Core source, root package version, and deployment/publishing
workflow contents were byte-compared with their state at the start of the task.
No changes to those files were introduced by this redesign.

## Automated checks

| Check | Result |
| --- | --- |
| Example tests, Flutter 3.50.1 | 28 passed; 7 opt-in screenshot captures skipped |
| Strict example analyzer, Flutter 3.50.1 | No issues |
| Example tests, Flutter 3.35.4 | 28 passed; 7 opt-in screenshot captures skipped; isolated copy |
| Strict example analyzer, Flutter 3.35.4 | No issues |
| Dart formatting, both SDKs | Passed; 15 files checked |
| Root package regression suite | 49 passed |
| Responsive layouts | 360, 393, 744, 1024, 1440; all screens, light and dark |
| Accessibility | Mobile touch-target sizes, target labels and text contrast passed Flutter guidelines; keyboard focus moves on Tab |
| Screenshot generation | 7 redesigned captures and 2 historical captures rendered successfully |
| Resource destinations | GitHub, pub.dev and API documentation returned HTTP 200 |

Model tests validate every synthetic valid/invalid pair against the actual public
validators. They also exercise unknown detection, sample/clear flows, masking,
placeholder snippets, review/reset, Telangana mismatch (`36` versus `29`), and
PAN consistency. Widget tests cover navigation, live statuses, sanitized JSON
expansion, clipboard feedback, theme switching and input preservation after resize.

## Build checks

- **Web:** final release builds passed on both Flutter 3.35.4 and 3.50.1 using
  `/id_doc_kit/`, matching the existing Pages path.
- **iOS simulator:** an unsigned debug simulator build succeeded with Xcode.
  Flutter 3.50 automatically migrated the native runner to its current iOS/UIScene
  configuration while building. Those generated source migrations were removed
  afterward to retain the existing older-SDK runner source. This is build-tool
  verification, not a clean-source native runner certification or device test.
- No Android build, physical-device run, native desktop build or browser automation
  suite is claimed. Existing staged platform-directory deletions were left alone.

No deployment, commit, push, release or package publication was performed.

## Known boundaries

This demo checks structure and demonstrates example-layer comparisons. It does
not verify identities, issue KYC decisions, or send a submission. The standalone
`material_ui` migration remains outside this work. Public API links describe the
currently published package and may differ from this unreleased local checkout.

Screenshot and widget-layout coverage is not a full screen-reader audit or
physical-device validation. Line-coverage percentages from earlier package work
are not relabeled as example-app coverage.
