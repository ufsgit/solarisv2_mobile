# Animation Improvement Plans (Part 1)

| # | Plan | Severity | Status | Scope |
| --- | --- | --- | --- | --- |
| 001 | [Animate conditional Status & assignment rows](001-animate-status-assignment-rows.md) | MEDIUM | DONE | `new_booking_page_view.dart` |
| 002 | [Crossfade skeleton to loaded custom field sections](002-animate-custom-fields-skeleton-swap.md) | LOW | DONE | `new_booking_page_view.dart` |
| 003 | [Animate active status filter pill in Home header](003-animate-home-filter-pill.md) | LOW | DONE | `home_view.dart` |
| 004 | [Add TactileScale press feedback to DetailedPage actions](004-add-tactile-scale-detailed-page.md) | MEDIUM | DONE | `detailed_page.dart` |
| 005 | [Soft entrance animation for Home empty state](005-animate-home-empty-state.md) | LOW | DONE | `home_view.dart` |

## Recommended Execution Order

1. `001-animate-status-assignment-rows.md` (highest leverage)
2. `004-add-tactile-scale-detailed-page.md` (brings `DetailedPage` in line with `Home` and `NewBooking`)
3. `002-animate-custom-fields-skeleton-swap.md`
4. `003-animate-home-filter-pill.md`
5. `005-animate-home-empty-state.md`

No dependencies between plans; each can be executed independently.
