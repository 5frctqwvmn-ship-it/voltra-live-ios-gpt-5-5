// AssignToVoltraPanel.swift
//
// V4.2 (b60-prep) ASSIGN TO VOLTRA panel — reskin of the per-exercise
// Voltra picker that previously lived inline in `ExerciseStartView` as
// `supersetSlotPicker`. This is the SINGLE visible entry point on the
// workout-selection screen for assigning the next exercise to a Voltra
// (LEFT / RIGHT) or driving both at once (MERGE), and for tagging the
// chain as a SUPERSET.
//
// Visual spec (see docs/handoff/screenshots/assign-panel-left-active.png
// and assign-panel-right-chain2-superset.png):
//
//   ┌──────────────────────────────────────────────────────────────────┐
//   │  ASSIGN TO VOLTRA   [#N IN CHAIN]            ◯ SUPERSET TAG      │  ← header row
//   │                                                                  │
//   │   ┌──────────┐   ┌──────────┐   ┌──────────┐                     │
//   │   │  (L)     │   │  (R)     │   │   ↑      │                     │
//   │   │  LEFT    │   │  RIGHT   │   │  MERGE   │                     │  ← three equal pills
//   │   └──────────┘   └──────────┘   └──────────┘                     │
//   └──────────────────────────────────────────────────────────────────┘
//      ^ outer hairline mint-tinted border on dark elevated surface
//
// Active pill: mint fill, inverted glyph + label (dark on mint).
// Inactive pill: dark elevated surface, mint glyph, light label, hairline
//                bgElev2/border outline.
// SUPERSET TAG: pill toggle in header row. Shows filled mint dot + accent
// outline when on, hollow dot + faint border when off. Locked-mode is
// surfaced via reduced opacity (consumer-facing).
//
// State: this view is purely a render of bindings; it does not mutate
// any state machine. The owning screen wires `assignment` to its
// per-exercise assignment state and `supersetTag` to MDM.supersetTag.
//
// Linked from:
//   - docs/handoff/entities/voltra_assignment_panel.md
//   - docs/handoff/03_CURRENT_FEATURE_SPEC.md (V4.2 §)
//   - docs/handoff/04_DECISIONS_AND_CONSTRAINTS.md (V4.2-D1)

import SwiftUI

struct AssignToVoltraPanel: View {

    /// The exercise's current assignment. The user taps a pill to change it.
    @Binding var assignment: DeviceSlotAssignment

    /// Toggled by the SUPERSET TAG pill in the header row. When the chain
    /// has already finalized, this should be passed in already-locked
    /// (handled by `supersetTagLocked`).
    @Binding var supersetTag: Bool

    /// True once the supersetTag has been locked by the chain finalizing
    /// (see `MultiDeviceManager.lockSupersetTag()`). The toggle still
    /// renders so the user can read the current value, but tap is a no-op.
    var supersetTagLocked: Bool = false

    /// 1-based chain position to surface as `#N IN CHAIN`. Pass `nil`
    /// when the user is on the first / only exercise of the session, or
    /// when chain context is not relevant (the badge then hides).
    var chainPosition: Int? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            headerRow
            pillRow
        }
        .padding(14)
        .background(VoltraColor.bgElev)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(VoltraColor.accent.opacity(0.45), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Header

    private var headerRow: some View {
        HStack(alignment: .center, spacing: 10) {
            Text("ASSIGN TO VOLTRA")
                .font(.system(size: 12, weight: .bold))
                .kerning(1.6)
                .foregroundColor(VoltraColor.textDim)
            if let n = chainPosition, n >= 1 {
                Text("#\(n) IN CHAIN")
                    .font(.system(size: 12, weight: .bold))
                    .kerning(1.4)
                    .foregroundColor(VoltraColor.textDim)
            }
            Spacer(minLength: 8)
            supersetTagToggle
        }
    }

    private var supersetTagToggle: some View {
        Button {
            guard !supersetTagLocked else { return }
            supersetTag.toggle()
        } label: {
            HStack(spacing: 6) {
                Circle()
                    .fill(supersetTag ? VoltraColor.accent : Color.clear)
                    .overlay(
                        Circle().stroke(supersetTag ? VoltraColor.accent
                                                    : VoltraColor.textFaint,
                                        lineWidth: 1)
                    )
                    .frame(width: 8, height: 8)
                Text("SUPERSET TAG")
                    .font(.system(size: 11, weight: .bold))
                    .kerning(1.2)
                    .foregroundColor(supersetTag ? VoltraColor.accent
                                                 : VoltraColor.textDim)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule().fill(VoltraColor.bgElev2)
            )
            .overlay(
                Capsule().stroke(supersetTag ? VoltraColor.accent
                                             : VoltraColor.border,
                                 lineWidth: 1)
            )
            .opacity(supersetTagLocked ? 0.55 : 1.0)
        }
        .buttonStyle(.plain)
        .disabled(supersetTagLocked)
        .accessibilityLabel("Superset tag")
        .accessibilityValue(supersetTag ? "On" : "Off")
    }

    // MARK: - Pills

    private var pillRow: some View {
        HStack(spacing: 10) {
            pill(for: .left)
            pill(for: .right)
            pill(for: .both)
        }
    }

    private func pill(for option: DeviceSlotAssignment) -> some View {
        let isSelected = (option == assignment)
        return Button {
            assignment = option
        } label: {
            VStack(spacing: 6) {
                glyph(for: option, selected: isSelected)
                Text(label(for: option))
                    .font(.system(size: 13, weight: .bold))
                    .kerning(1.4)
                    .foregroundColor(isSelected ? VoltraColor.bg : VoltraColor.text)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isSelected ? VoltraColor.accent : VoltraColor.bgElev2)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? VoltraColor.accent
                                       : VoltraColor.accent.opacity(0.18),
                            lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label(for: option))
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    /// Glyph rendered above the label. LEFT/RIGHT use a filled circle
    /// containing the letter; on selected pills the colors invert so the
    /// circle reads as a dark badge on the mint fill (matches IMG_2406 /
    /// IMG_2408 reference). MERGE uses an upward-merging-arrow vector.
    @ViewBuilder
    private func glyph(for option: DeviceSlotAssignment, selected: Bool) -> some View {
        switch option {
        case .left:
            letterBadge("L", selected: selected)
        case .right:
            letterBadge("R", selected: selected)
        case .both:
            mergeGlyph(selected: selected)
        }
    }

    private func letterBadge(_ letter: String, selected: Bool) -> some View {
        // Selected: dark circle, mint letter (inverted).
        // Inactive: mint circle, dark letter.
        let circleFill: Color = selected ? VoltraColor.bg     : VoltraColor.accent
        let letterColor: Color = selected ? VoltraColor.accent : VoltraColor.bg
        return ZStack {
            Circle().fill(circleFill)
            Text(letter)
                .font(.system(size: 14, weight: .heavy))
                .foregroundColor(letterColor)
        }
        .frame(width: 26, height: 26)
    }

    private func mergeGlyph(selected: Bool) -> some View {
        // Two strokes converging into a single upward stem (Y-shape).
        let stroke: Color = selected ? VoltraColor.bg : VoltraColor.accent
        return MergeArrowShape()
            .stroke(stroke, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            .frame(width: 22, height: 26)
    }

    private func label(for option: DeviceSlotAssignment) -> String {
        switch option {
        case .left:  return "LEFT"
        case .right: return "RIGHT"
        case .both:  return "MERGE"   // V4.2: BOTH renders as MERGE in this panel
        }
    }
}

/// Y-shaped merge arrow: two diagonals converging into a vertical stem
/// with a small upward arrowhead. Drawn into a 22 × 26 frame.
private struct MergeArrowShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let midX = rect.midX
        let topY = rect.minY + 2
        let joinY = rect.midY - 1
        let bottomY = rect.maxY - 1
        let leftX = rect.minX + 2
        let rightX = rect.maxX - 2
        // Left diagonal
        p.move(to: CGPoint(x: leftX, y: bottomY))
        p.addLine(to: CGPoint(x: midX, y: joinY))
        // Right diagonal
        p.move(to: CGPoint(x: rightX, y: bottomY))
        p.addLine(to: CGPoint(x: midX, y: joinY))
        // Vertical stem
        p.move(to: CGPoint(x: midX, y: joinY))
        p.addLine(to: CGPoint(x: midX, y: topY))
        // Arrowhead
        p.move(to: CGPoint(x: midX - 4, y: topY + 4))
        p.addLine(to: CGPoint(x: midX, y: topY))
        p.addLine(to: CGPoint(x: midX + 4, y: topY + 4))
        return p
    }
}

/// Preview-only host that owns the mutable state Xcode previews need.
private struct AssignPanelPreviewHost: View {
    @State var assignment: DeviceSlotAssignment
    @State var tag: Bool
    var chainPosition: Int? = nil
    var locked: Bool = false

    var body: some View {
        AssignToVoltraPanel(
            assignment: $assignment,
            supersetTag: $tag,
            supersetTagLocked: locked,
            chainPosition: chainPosition
        )
        .padding()
        .background(VoltraColor.bg)
    }
}

#Preview("LEFT active, tag off") {
    AssignPanelPreviewHost(assignment: .left, tag: false)
}

#Preview("RIGHT active, #2 in chain, tag on") {
    AssignPanelPreviewHost(assignment: .right, tag: true, chainPosition: 2)
}

#Preview("MERGE active, tag locked on") {
    AssignPanelPreviewHost(assignment: .both, tag: true, locked: true)
}
