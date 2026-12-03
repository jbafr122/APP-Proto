//
//  FlowLayout.swift
//  JobDaily
//
//  Created for the hi-fi onboarding redesign
//  Places chips left to right and wraps to a new row when the next one doesn't fit,
//  so each row holds as many chips as their word length allows

import SwiftUI

struct FlowLayout: Layout {
    // Space between chips in a row (Figma: 12 to 15)
    var horizontalSpacing: CGFloat = 12
    // Space between rows (Figma: 10)
    var verticalSpacing: CGFloat = 10

    // SwiftUI asks: "given this much width, how big will you be?"
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        return arrange(subviews, maxWidth: maxWidth).totalSize
    }

    // SwiftUI says: "here's your rectangle, place your children in it."
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let arrangement = arrange(subviews, maxWidth: bounds.width)
        for item in arrangement.items {
            subviews[item.index].place(
                at: CGPoint(x: bounds.minX + item.origin.x, y: bounds.minY + item.origin.y),
                anchor: .topLeading,
                proposal: ProposedViewSize(item.size)
            )
        }
    }

    // Where one child goes
    private struct Item {
        let index: Int
        var origin: CGPoint
        let size: CGSize
    }

    // The shared math for both methods above: walk the children in order, filling each row
    // until the next child would overflow it
    private func arrange(_ subviews: Subviews, maxWidth: CGFloat) -> (items: [Item], totalSize: CGSize) {
        var items: [Item] = []
        var rowStart = 0           // index into items where the current row starts
        var x: CGFloat = 0         // where the next chip goes in the current row
        var y: CGFloat = 0         // top of the current row
        var rowHeight: CGFloat = 0
        var widestRow: CGFloat = 0

        for index in subviews.indices {
            // The chip's natural size (its full text on one line)
            var size = subviews[index].sizeThatFits(.unspecified)
            // A chip wider than the whole row is squeezed to fit; its text truncates with "…"
            if size.width > maxWidth {
                size = subviews[index].sizeThatFits(ProposedViewSize(width: maxWidth, height: nil))
                size.width = min(size.width, maxWidth)
            }

            // Doesn't fit in this row: finish the row and start a new one below it
            if x > 0 && x + size.width > maxWidth {
                centerRowVertically(&items, from: rowStart, rowHeight: rowHeight)
                y += rowHeight + verticalSpacing
                x = 0
                rowHeight = 0
                rowStart = items.count
            }

            items.append(Item(index: index, origin: CGPoint(x: x, y: y), size: size))
            x += size.width + horizontalSpacing
            rowHeight = max(rowHeight, size.height)
            widestRow = max(widestRow, x - horizontalSpacing)
        }
        centerRowVertically(&items, from: rowStart, rowHeight: rowHeight)

        let width = maxWidth.isFinite ? maxWidth : widestRow
        return (items, CGSize(width: width, height: items.isEmpty ? 0 : y + rowHeight))
    }

    // Chips in a row may differ in height (for example a text field among chips); this lines
    // them up on the row's middle
    private func centerRowVertically(_ items: inout [Item], from start: Int, rowHeight: CGFloat) {
        for i in start..<items.count {
            items[i].origin.y += (rowHeight - items[i].size.height) / 2
        }
    }
}

#Preview {
    FlowLayout {
        ForEach(UserProfile.defaultInterests, id: \.self) { Chip(title: $0, onRemove: {}) }
        Chip(title: "+ Add", style: .white)
    }
    .padding()
    .background(Theme.background)
}
