# 002 — Crossfade skeleton to loaded custom field sections

- **Status**: DONE
- **Commit**: 08bc1ef
- **Severity**: LOW
- **Category**: Missed opportunities
- **Estimated scope**: 1 file (`solarisv2/lib/new_booking/new_booking_page_view.dart`), ~15 lines

## Problem

When `Enquiry For` loads defaults or changes, `solarisv2/lib/new_booking/new_booking_page_view.dart:556-565` swaps directly between `_FormSectionSkeleton`, dynamic `CustomFieldSection` cards, and `_buildFallbackContactSection` with no transition:

```dart
// solarisv2/lib/new_booking/new_booking_page_view.dart:556-565 — current
                    if (_viewModel.isLoadingCustomFields)
                      _buildLoadingCustomFieldsCard(m)
                    else if (_viewModel.customSections.isNotEmpty)
                      ..._viewModel.customSections.map(
                        (section) => Padding(
                          padding: EdgeInsets.only(bottom: m.sectionGap),
                          child: _buildDynamicSection(section, m),
                        ),
                      )
                    else ...[
                      _buildFallbackContactSection(m),
                      SizedBox(height: m.sectionGap),
                    ],
```

## Target

Wrap the conditional branch in `AnimatedSwitcher` (`duration: const Duration(milliseconds: 200)`, `switchInCurve: Curves.easeOutCubic`, `switchOutCurve: Curves.easeInCubic`) with `FadeTransition` and a subtle `ScaleTransition` (`0.98 -> 1.0`, never `0.0`), keyed by loading/sections state.

## Repo conventions to follow

- `solarisv2/lib/new_booking/new_booking_page_view.dart:1572-1580` uses `220ms` `Curves.easeOutCubic`.

## Steps

1. In `solarisv2/lib/new_booking/new_booking_page_view.dart`, wrap the `isLoadingCustomFields` / `customSections` / fallback branch inside `AnimatedSwitcher(duration: const Duration(milliseconds: 200), switchInCurve: Curves.easeOutCubic, switchOutCurve: Curves.easeInCubic, transitionBuilder: ...)`.
2. Return a keyed `Column` for each of the 3 states (`ValueKey('loading')`, `ValueKey('sections_${_viewModel.customSections.length}')`, `ValueKey('fallback')`).

## Boundaries

- Do NOT modify `new_booking_viewmodel.dart` or `SkeletonBox`.
- Do NOT stagger individual cards inside the loaded `Column`.

## Verification

- **Mechanical**: `cd solarisv2; flutter analyze lib\new_booking` exits 0 with `No issues found!`.
- **Feel check**: Change `Enquiry For` selection and confirm the skeleton crossfades into the new sections in ~200ms without a hard visual snap.
- **Done when**: Skeleton-to-content transition is smooth and `flutter analyze lib\new_booking` passes.
