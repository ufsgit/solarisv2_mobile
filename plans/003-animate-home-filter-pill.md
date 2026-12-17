# 003 — Animate active status filter pill in Home header

- **Status**: DONE
- **Commit**: 08bc1ef
- **Severity**: LOW
- **Category**: Missed opportunities
- **Estimated scope**: 1 file (`solarisv2/lib/Home/home_view.dart`), ~18 lines

## Problem

When a status filter is applied or cleared on Home, `solarisv2/lib/Home/home_view.dart:363-399` mounts/unmounts the `Status: <filter> ×` pill immediately, shifting the lead list abruptly:

```dart
// solarisv2/lib/Home/home_view.dart:363-366 — current
              if (hasFilter)
                Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 10),
                  child: Align(
```

## Target

Wrap the conditional pill in `AnimatedSize` (`duration: const Duration(milliseconds: 180)`, `curve: Curves.easeOutCubic`, `alignment: Alignment.topLeft`) + `AnimatedSwitcher` (`duration: const Duration(milliseconds: 180)`, `FadeTransition` + `ScaleTransition(0.95 -> 1.0)`).

## Repo conventions to follow

- `solarisv2/lib/widgets/tactile_scale.dart` is already used on the pill at `home_view.dart:368`.

## Steps

1. In `solarisv2/lib/Home/home_view.dart`, replace `if (hasFilter) Padding(...)` inside `_FloatingSearchHeader` with `AnimatedSize(duration: const Duration(milliseconds: 180), curve: Curves.easeOutCubic, child: hasFilter ? Padding(...) : const SizedBox.shrink())`.

## Boundaries

- Do NOT animate the search input width or the lead list cards on filter change.
- Do NOT modify `home_viewmodel.dart`.

## Verification

- **Mechanical**: `cd solarisv2; flutter analyze` reports zero issues in `lib\Home\home_view.dart`.
- **Feel check**: Select a status in the filter sheet and tap the pill `×` to clear; confirm the header expands/collapses smoothly in ~180ms.
- **Done when**: Filter pill enters/exits smoothly and analyzer passes.
