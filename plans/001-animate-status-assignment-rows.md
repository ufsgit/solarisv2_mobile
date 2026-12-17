# 001 — Animate conditional Status & assignment rows

- **Status**: DONE
- **Commit**: 08bc1ef
- **Severity**: MEDIUM
- **Category**: Missed opportunities
- **Estimated scope**: 1 file (`solarisv2/lib/new_booking/new_booking_page_view.dart`), ~20 lines

## Problem

Changing `Status` in `Status & assignment` (`solarisv2/lib/new_booking/new_booking_page_view.dart:1177-1309`) conditionally mounts or unmounts `Company`, `Branch`, `Department`, `Employee`, `Follow Up Date`, and `Remark / Note` rows instantaneously with no height or opacity bridge:

```dart
// solarisv2/lib/new_booking/new_booking_page_view.dart:1177-1180 — current
          if (rule?.showCompany == true) ...[
            const _RowDivider(),
            _OrgSelectRow(
```

Because up to six rows can appear or vanish at once, the card height snaps abruptly and gives no visual cue of what just unlocked or locked.

## Target

Wrap the conditional rows block inside `AnimatedSize` (`duration: Duration(milliseconds: 220)`, `curve: Curves.easeOutCubic`) and `AnimatedSwitcher` (`duration: Duration(milliseconds: 200)`, `switchInCurve: Curves.easeOutCubic`, `switchOutCurve: Curves.easeInCubic`) using `FadeTransition` (`opacity: 0 -> 1`) + `SizeTransition` or `AnimatedSize` on the parent `Column`:

```dart
// target
AnimatedSize(
  duration: const Duration(milliseconds: 220),
  curve: Curves.easeOutCubic,
  alignment: Alignment.topCenter,
  child: Column(
    children: [
      // each conditional row wrapped in AnimatedSwitcher(duration: 200ms)
    ],
  ),
)
```

## Repo conventions to follow

- `solarisv2/lib/new_booking/new_booking_page_view.dart:1572-1580` already uses `duration: const Duration(milliseconds: 220)` with `Curves.easeOutCubic` (`sizeCurve: Curves.easeOutCubic`) for `_SectionCard` expand/collapse.

## Steps

1. In `solarisv2/lib/new_booking/new_booking_page_view.dart`, inside `_buildStatusAndAssignmentSection`, wrap the `Column` of conditional rows (`showCompany`, `showBranch`, `showDepartment`, `showEmployee`, `followUpEnabled`, `isRemark`) in `AnimatedSize(duration: const Duration(milliseconds: 220), curve: Curves.easeOutCubic, alignment: Alignment.topCenter, child: ...)`.
2. Wrap each conditional child group (or the conditional container keyed by `'${rule?.isTransfer ?? 0}_${_viewModel.followUpEnabled}_${rule?.isRemark ?? false}'`) in `AnimatedSwitcher(duration: const Duration(milliseconds: 200), switchInCurve: Curves.easeOutCubic, switchOutCurve: Curves.easeInCubic)`.

## Boundaries

- Do NOT modify `new_booking_viewmodel.dart`, `new_booking_model.dart`, or status-rule logic.
- Do NOT add spring overshoot (`Curves.easeOutBack`); keep `Curves.easeOutCubic` so form expansion stays calm.
- Do NOT add new dependencies.

## Verification

- **Mechanical**: `cd solarisv2; flutter analyze lib\new_booking` exits 0 with `No issues found!`.
- **Feel check**: Open `New lead`, switch `Status` between statuses with different `isTransfer` / `isFollow` / `isRemark` rules, and confirm:
  - The `Status & assignment` card expands/contracts smoothly in ~220ms with no layout jump.
  - Rapidly switching statuses mid-transition retargets smoothly without restarting from zero.
- **Done when**: Conditional rows animate smoothly on status change and `flutter analyze lib\new_booking` passes.
