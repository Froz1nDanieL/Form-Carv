# FormCarv Profile Redesign QA

## Evidence

- Source: `design/profile-reference-original.png` (`1179x2676`).
- Normalized source: `design/profile-reference-crop-390x844.png`; cropped from `x=0, y=130, w=1179, h=2546` to exclude source-only device chrome.
- Implementation: `design/implementation-profile-browser-390x844.png` (`390x844`, DPR 1).
- Combined comparison: `design/profile-comparison-390x844.png`.
- Wide verification: `design/implementation-profile-browser-768x1024.png`.
- State: signed-in shell, Profile tab selected, initial scroll position.
- Browser: local headless Google Chrome using the approved browser workflow.

## Comparison History

1. First implementation matched the reference hierarchy but the goal and quick-action cards were too tall, pushing the account section below the first viewport.
2. Reduced only avatar and card internals, retained 20pt page margins and 28pt card radii, and recaptured at the same viewport.
3. Final comparison has no P0, P1, or P2 mismatches. The omitted shadows, teal palette, real profile image, FormCarv copy, and two relevant top actions are intentional product adaptations.

## Interaction And Runtime Checks

- Selected Profile from the existing bottom navigation before capture.
- Chrome console and page errors: none at `390x844` and `768x1024`.
- Widget tests cover compact layout, 2x text scaling, fixed bottom navigation, logout callback, flat borders, and absence of profile card shadows.
- The gradient reaches opaque `#FFFFFF`; all non-profile page backgrounds use opaque `#FFFFFF`.

final result: passed
