import SwiftUI

struct ShipOverlayView: View {
    let ships: [Ship]
    let fieldOfViewDegrees: Double
    let onSelect: (Ship) -> Void

    var body: some View {
        GeometryReader { geometry in
            ForEach(ships) { ship in
                if let offset = ship.headingOffset {
                    let x = GeographicMath.screenX(
                        headingOffset: offset,
                        fieldOfViewDegrees: fieldOfViewDegrees
                    ) * geometry.size.width

                    ShipMarkerButton(ship: ship) {
                        onSelect(ship)
                    }
                    .position(x: x, y: geometry.size.height * 0.42)
                }
            }
        }
        .allowsHitTesting(true)
    }
}

private struct ShipMarkerButton: View {
    let ship: Ship
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: "ferry.fill")
                    .font(.title2)
                    .padding(8)
                    .background(.blue.opacity(0.85), in: Circle())

                VStack(spacing: 2) {
                    Text(ship.displayName)
                        .font(.caption.bold())
                        .lineLimit(1)
                    Text(ship.formattedDistance)
                        .font(.caption2)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 8))
            }
            .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ZStack {
        Color.black
        ShipOverlayView(
            ships: [],
            fieldOfViewDegrees: 24,
            onSelect: { _ in }
        )
    }
}
