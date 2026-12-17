# 005 — Soft entrance animation for Home empty state

- **Status**: DONE
- **Commit**: 08bc1ef
- **Severity**: LOW
- **Category**: Missed opportunities
- **Estimated scope**: 1 file (`solarisv2/lib/Home/home_view.dart`), ~15 lines

## Problem

When no leads match a search/filter, `_EmptyState` (`solarisv2/lib/Home/home_view.dart:193-201`) pops onto screen with no transition.

## Target

Wrap `_EmptyState`'s `Column` in a `TweenAnimationBuilder<double>` (`tween: Tween(begin: 0.0, end: 1.0)`, `duration: const Duration(milliseconds: 280)`, `curve: Curves.easeOutCubic`) driving `Opacity` (`0 -> 1`) and `Transform.scale` (`0.94 -> 1.0`).

## Repo conventions to follow

- `solarisv2/lib/Home/home_view.dart:618` (`_EmptyState`).

## Steps

1. In `solarisv2/lib/Home/home_view.dart`, wrap the `Column` returned by `_EmptyState.build` in `TweenAnimationBuilder<double>` animating opacity `0 -> 1` and scale `0.94 -> 1.0` over `280ms` with `Curves.easeOutCubic`.

## Boundaries

- Do NOT animate individual lead cards in `ListView.separated`.
- Do NOT block touch/pull-to-refresh while animating.

## Verification

- **Mechanical**: `cd solarissv2; flutter analyze` reports zero issues in `lib\Home\home_view.dart`.
- **Feel check**: Search for a non-existent lead name and confirm `_EmptyState` fades and scales gently from `0.94 -> 1.0` in ~280ms.
- **Done when**: `_EmptyState` animates softly on appear and analyzer passes.
