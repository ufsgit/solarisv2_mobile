# 004 — Add TactileScale press feedback to DetailedPage actions

- **Status**: DONE
- **Commit**: 08bc1ef
- **Severity**: MEDIUM
- **Category**: Missed opportunities
- **Estimated scope**: 1 file (`solarisv2/lib/detailed_page/detailed_page.dart`), ~20 lines

## Problem

`DetailedPage` (`solarisv2/lib/detailed_page/detailed_page.dart`) uses `InkWell` / `FilledButton.icon` without pointer-down scale feedback at lines `325` (call button), `350` (status pill), `490` (Follow Up Date card), `604` (Save button), and `657` (`_CircleIconButton`), whereas `Home` and `NewBooking` both use `TactileScale`.

## Target

Import `../widgets/tactile_scale.dart` and wrap the interactive pills/buttons in `TactileScale(pressedScale: 0.965, enableHaptic: true, ...)` so pointer-down responds in `85ms` (`Curves.easeOut`) and releases in `220ms` (`Curves.easeOutBack`).

## Repo conventions to follow

- `solarisv2/lib/widgets/tactile_scale.dart` (`TactileScale`)
- Exemplar: `solarisv2/lib/new_booking/new_booking_page_view.dart:627`

## Steps

1. Import `../widgets/tactile_scale.dart` in `solarisv2/lib/detailed_page/detailed_page.dart`.
2. Wrap `_CircleIconButton`'s `InkWell` (line `657`), the call button (line `325`), status pill (line `350`), Follow Up Date card (line `490`), and Save button (line `604`) with `TactileScale`.

## Boundaries

- Do NOT modify `detailed_page_viewmodel.dart` or `detailed_page_model.dart`.
- Do NOT change layout dimensions or colors.

## Verification

- **Mechanical**: `cd solarisv2; flutter analyze lib\detailed_page` exits 0 with `No issues found!`.
- **Feel check**: Tap and hold each button/pill on `DetailedPage` and confirm immediate `0.965` scale-down on touch-down and smooth release on touch-up.
- **Done when**: All primary controls in `DetailedPage` use `TactileScale` and analyzer passes.
