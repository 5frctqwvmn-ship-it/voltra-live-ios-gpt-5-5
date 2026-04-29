# Entity: ASSIGN TO VOLTRA Panel (V4.2)

> Atomic concept doc for the V4.2 ASSIGN TO VOLTRA panel — the single
> visible entry point on the workout-selection screen for binding the
> upcoming exercise to a specific Voltra (LEFT / RIGHT) or driving both
> at once (MERGE), and for tagging the chain as a SUPERSET.
>
> Linked from:
> - [03_CURRENT_FEATURE_SPEC.md](../03_CURRENT_FEATURE_SPEC.md) §V4.2
> - [04_DECISIONS_AND_CONSTRAINTS.md](../04_DECISIONS_AND_CONSTRAINTS.md) V4.2-D1
> - [09_NEXT_AGENT_PROMPT.md](../09_NEXT_AGENT_PROMPT.md) §V4.2 Clarifications (Q1, Q2, Q3)
>
> First seeded **2026-04-29** (V4.2 narrow panel pass) on branch
> `feat/v4-2-assign-panel` from `release/v0.4.38-build60`.

## What it is

A single SwiftUI component, [`AssignToVoltraPanel`](../../../VoltraLive/Logging/Views/AssignToVoltraPanel.swift),
mounted at the top of TWO workout-selection screens whenever both
Voltras are paired (`mdm.left.isConnected && mdm.right.isConnected`):

- [`ExerciseStartView`](../../../VoltraLive/Logging/Views/ExerciseStartView.swift) — smart-start screen (replaces the b48/b53 inline `supersetSlotPicker`).
- [`ExerciseDetailView`](../../../VoltraLive/Logging/Views/ExerciseDetailView.swift) — exercise-config screen (replaces the b49 `dualVoltraTopPanel` plus its child `mergeButton` and `supersetTagDot`).

Same component, same visual treatment, two slightly different state
adapters — see "State bindings" below.

## Visual reference (committed in this branch)

- [assign-panel-left-active.jpeg](../screenshots/assign-panel-left-active.jpeg) — LEFT pill active, SUPERSET TAG off.
- [assign-panel-right-chain2-superset.jpeg](../screenshots/assign-panel-right-chain2-superset.jpeg) — RIGHT pill active, `#2 IN CHAIN` badge visible, SUPERSET TAG on.
- [superset-top-strip-reference.jpeg](../screenshots/superset-top-strip-reference.jpeg) — live superset top strip, **contextual reference only**. The top strip is **not** implemented in this V4.2 narrow pass.

## Layout

```
┌──────────────────────────────────────────────────────────────────┐
│  ASSIGN TO VOLTRA   [#N IN CHAIN]            ◯ SUPERSET TAG      │
│                                                                  │
│   ┌──────────┐   ┌──────────┐   ┌──────────┐                     │
│   │   (L)    │   │   (R)    │   │    ↑     │                     │
│   │   LEFT   │   │   RIGHT  │   │   MERGE  │                     │
│   └──────────┘   └──────────┘   └──────────┘                     │
└──────────────────────────────────────────────────────────────────┘
```

- **Outer frame:** `VoltraColor.bgElev` fill, 14 pt corner radius, hairline
  outline `VoltraColor.accent.opacity(0.45)`.
- **Header row:** `ASSIGN TO VOLTRA` label (`textDim`, 12 pt bold, kerned 1.6)
  with optional `#N IN CHAIN` badge inline. SUPERSET TAG capsule pill on the
  trailing edge.
- **Pill row:** three equal-width tiles in an `HStack`. Glyph stacked above
  label (`VStack` spacing 6).
- **Active pill:** `accent` fill, glyph and label rendered in `bg` (inverted).
  For LEFT/RIGHT the letter badge inverts: dark circle (`bg`) with a mint
  letter (`accent`) inside.
- **Inactive pill:** `bgElev2` fill, mint glyph, light text label, hairline
  `accent.opacity(0.18)` outline so the trio reads as a connected control.
- **MERGE glyph:** Y-shaped converging arrow (two diagonals joining at the
  center of the tile and rising to a small upward arrowhead) rendered as a
  `Shape`, not an SF Symbol — closer to the IMG_2406/IMG_2408 reference.

## State bindings

### From `ExerciseStartView`

| Binding | Source | Notes |
|---|---|---|
| `assignment: DeviceSlotAssignment` | `supersetSlot` (`@State`, type `DeviceSlotAssignment`) | Persisted onto `logging.activeInstance?.assignedVoltra` at commit / start time (`commitSupersetEntry()`). Unchanged from b53. Direct two-way binding. |
| `supersetTag: Bool` | `mdm.supersetTag` (`@Published`) | Direct two-way binding. |
| `supersetTagLocked: Bool` | `mdm.supersetTagLocked` (read-only) | When true, the SUPERSET TAG pill renders at 0.55 opacity and ignores taps. |
| `chainPosition: Int?` | `mdm.supersetChain.count + 1` when `count >= 1`, else nil | Badge appears once at least one prior entry exists. |

### From `ExerciseDetailView`

The exercise-config screen has TWO state fields representing the
assignment (`supersetSlot: DeviceSlot` and `mdm.workoutMode`) and a
distinct user-facing rule for MERGE:

| Binding | Source | Adapter |
|---|---|---|
| `assignment` | `supersetSlot` + `mdm.workoutMode` | Computed `Binding<DeviceSlotAssignment>` (`assignmentBinding`). Read: `.both` if `workoutMode == .combined`, else `.left`/`.right` per `supersetSlot`. Write: LEFT/RIGHT clears Combined back to Independent and sets `supersetSlot`; MERGE engages Combined and runs the b51 even-snap on `pendingPlannedWeightLb`, `upcomingEccLb`, `upcomingChainsLb`. |
| `supersetTag`, `supersetTagLocked`, `chainPosition` | Same as `ExerciseStartView`. | — |

The MERGE pill is internally rate-limited by `mergeDisabled`
(`mdm.supersetChain.count >= 2`); when blocked, the binding setter
short-circuits, preserving the b56 chain-incompatibility rule.

The panel is purely declarative — it does NOT mutate the chain, the
pairing state, or Twin Mode. Those state machines remain in
[`MultiDeviceManager`](../../../VoltraLive/BLE/Dual/MultiDeviceManager.swift)
and [`LoggingStore`](../../../VoltraLive/Logging/Persistence/LoggingStore.swift).
This is a reskin, not a rebuild.

## When it appears

- Smart-start screen ([`ExerciseStartView`](../../../VoltraLive/Logging/Views/ExerciseStartView.swift)) — top of the scroll content, above `setHeader` and `lastSessionCard`.
- Exercise-config screen ([`ExerciseDetailView`](../../../VoltraLive/Logging/Views/ExerciseDetailView.swift)) — first element of the scroll content, above `historyStrip`.
- On both screens visibility is gated by `mdm.left.connectionState.isConnected && mdm.right.connectionState.isConnected`. (The gate variables — `inSupersetMode` on Start, `showsDualVoltraPanel` on Detail — are legacy names that predate b49's unification: the gate is "dual-paired," not "workout-mode-driven.")

## Out of scope for this entity (V4.2 narrow pass)

- Live superset top strip on the live-capture screen ([reference](../screenshots/superset-top-strip-reference.jpeg)).
- Q4 (DROP-armed weight-button override) is documented in
  [09_NEXT_AGENT_PROMPT.md §V4.2 Clarifications](../09_NEXT_AGENT_PROMPT.md)
  but is not implemented by this panel. That belongs to the dropset
  state-machine entity.
- Q5 (V1-style superset top switcher mounted in `LiveCaptureViewV2`).

## Design tokens used

All from [`VoltraTheme.swift`](../../../VoltraLive/Views/VoltraTheme.swift)
per [Q1 of V4.2 Clarifications](../09_NEXT_AGENT_PROMPT.md): `bg`, `bgElev`,
`bgElev2`, `border`, `text`, `textDim`, `textFaint`, `accent`. No new tokens
added in this commit.
