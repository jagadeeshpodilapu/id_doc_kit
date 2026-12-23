# Showcase screenshots

[Example guide](../../README.md) · [Verification](../verification.md)

These are real Flutter widget-renderer captures at a device pixel ratio of 1,
using loaded Roboto, Material Icons and a local monospace font. They are not
mockups. The original demo was captured from the redesign's starting commit;
redesigned screenshots use fictional structural fixtures.

## Desktop · 1440 × 1000

| Original | Redesigned |
| --- | --- |
| ![Original desktop](before-1440.png) | ![Explore desktop](explore-1440.png) |

![Validation playground](playground-1440.png)

![Business onboarding](onboarding-1440.png)

![Dark playground](playground-dark-1440.png)

## Mobile · 393 × 1000

| Original | Explore | Playground | Onboarding |
| --- | --- | --- | --- |
| ![Original mobile](before-393.png) | ![Explore mobile](explore-393.png) | ![Playground mobile](playground-393.png) | ![Onboarding mobile](onboarding-393.png) |

Mobile panels intentionally continue below the fold in a single vertical scroll.
Code blocks have their own horizontal scroll, so long code does not widen the app.

## Refresh redesigned captures

From `example/`:

```sh
flutter test test/screenshots_test.dart \
  --update-goldens --dart-define=CAPTURE_SCREENSHOTS=true
```

Captures are opt-in and skipped by default. They document the interface rather
than enforce cross-platform pixel equality. The screenshot helper loads fonts
from the installed Flutter SDK; on macOS it uses Menlo for code and otherwise
falls back to Roboto for the capture's monospace alias. Font/platform differences
can affect pixels without changing the UI behavior.

Do not replace screenshots with captures containing real customer identifiers.
