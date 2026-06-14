import SwiftUI

struct GameGridView: View {
    @ObservedObject var vm: GameViewModel
    let cellSize: CGFloat

    private let gap: CGFloat = 2

    var body: some View {
        VStack(spacing: gap) {
            ForEach(0..<GameViewModel.gridSize, id: \.self) { row in
                HStack(spacing: gap) {
                    ForEach(0..<GameViewModel.gridSize, id: \.self) { col in
                        cellView(row: row, col: col)
                    }
                }
            }
        }
        .padding(6)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(white: 0.14))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(white: 0.25), lineWidth: 1)
        )
    }

    @ViewBuilder
    func cellView(row: Int, col: Int) -> some View {
        let key = "\(row),\(col)"
        let filled = vm.grid[row][col]
        let isPreview = vm.previewCells.contains(key)
        let isValid = vm.previewValid

        ZStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(cellBackground(filled: filled, isPreview: isPreview, isValid: isValid))
                .frame(width: cellSize, height: cellSize)

            if let color = filled {
                // Gloss highlight on filled cells
                RoundedRectangle(cornerRadius: 4)
                    .fill(
                        LinearGradient(
                            colors: [.white.opacity(0.25), .clear],
                            startPoint: .topLeading,
                            endPoint: .center
                        )
                    )
                    .frame(width: cellSize, height: cellSize)
                    .allowsHitTesting(false)

                RoundedRectangle(cornerRadius: 4)
                    .stroke(color.opacity(0.5), lineWidth: 1)
                    .frame(width: cellSize, height: cellSize)
            }
        }
        .animation(.easeOut(duration: 0.12), value: filled != nil)
        .animation(.easeOut(duration: 0.08), value: isPreview)
    }

    func cellBackground(filled: Color?, isPreview: Bool, isValid: Bool) -> Color {
        if let color = filled {
            return color
        }
        if isPreview {
            return isValid
                ? vm.previewColor.opacity(0.55)
                : Color.red.opacity(0.45)
        }
        return Color(white: 0.22)
    }
}
