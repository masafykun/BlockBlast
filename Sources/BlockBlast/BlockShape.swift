import SwiftUI

struct BlockShape: Identifiable, Equatable {
    let id: UUID
    let cells: [(row: Int, col: Int)]
    let color: Color

    init(cells: [(Int, Int)], color: Color) {
        self.id = UUID()
        self.cells = cells.map { (row: $0.0, col: $0.1) }
        self.color = color
    }

    static func == (lhs: BlockShape, rhs: BlockShape) -> Bool { lhs.id == rhs.id }

    var width: Int  { (cells.map(\.col).max() ?? 0) + 1 }
    var height: Int { (cells.map(\.row).max() ?? 0) + 1 }

    static func random() -> BlockShape { allShapes.randomElement()! }

    static let allShapes: [BlockShape] = [
        // 1x1
        BlockShape(cells: [(0,0)], color: .yellow),
        // Horizontal bars
        BlockShape(cells: [(0,0),(0,1)], color: .cyan),
        BlockShape(cells: [(0,0),(0,1),(0,2)], color: .green),
        BlockShape(cells: [(0,0),(0,1),(0,2),(0,3)], color: .blue),
        BlockShape(cells: [(0,0),(0,1),(0,2),(0,3),(0,4)], color: .indigo),
        // Vertical bars
        BlockShape(cells: [(0,0),(1,0)], color: .cyan),
        BlockShape(cells: [(0,0),(1,0),(2,0)], color: .green),
        BlockShape(cells: [(0,0),(1,0),(2,0),(3,0)], color: .blue),
        BlockShape(cells: [(0,0),(1,0),(2,0),(3,0),(4,0)], color: .indigo),
        // 2x2
        BlockShape(cells: [(0,0),(0,1),(1,0),(1,1)], color: .red),
        // 3x3
        BlockShape(cells: [(0,0),(0,1),(0,2),(1,0),(1,1),(1,2),(2,0),(2,1),(2,2)], color: .red),
        // 2x3 / 3x2
        BlockShape(cells: [(0,0),(0,1),(1,0),(1,1),(2,0),(2,1)], color: .orange),
        BlockShape(cells: [(0,0),(0,1),(0,2),(1,0),(1,1),(1,2)], color: .orange),
        // L-shapes
        BlockShape(cells: [(0,0),(1,0),(2,0),(2,1)], color: .orange),
        BlockShape(cells: [(0,0),(0,1),(0,2),(1,0)], color: .orange),
        BlockShape(cells: [(0,0),(0,1),(1,1),(2,1)], color: .orange),
        BlockShape(cells: [(0,2),(1,0),(1,1),(1,2)], color: .orange),
        // J-shapes
        BlockShape(cells: [(0,0),(0,1),(1,0),(2,0)], color: .purple),
        BlockShape(cells: [(0,0),(0,1),(0,2),(1,2)], color: .purple),
        BlockShape(cells: [(0,1),(1,1),(2,0),(2,1)], color: .purple),
        BlockShape(cells: [(1,0),(1,1),(1,2),(0,0)], color: .purple),
        // T-shapes
        BlockShape(cells: [(0,0),(0,1),(0,2),(1,1)], color: .pink),
        BlockShape(cells: [(0,0),(1,0),(1,1),(2,0)], color: .pink),
        BlockShape(cells: [(0,1),(1,0),(1,1),(1,2)], color: .pink),
        BlockShape(cells: [(0,0),(0,1),(1,0),(2,0),(2,1)], color: .teal),
        // S/Z shapes
        BlockShape(cells: [(0,1),(0,2),(1,0),(1,1)], color: .mint),
        BlockShape(cells: [(0,0),(0,1),(1,1),(1,2)], color: .mint),
        BlockShape(cells: [(0,0),(1,0),(1,1),(2,1)], color: .mint),
        BlockShape(cells: [(0,1),(1,0),(1,1),(2,0)], color: .mint),
    ]
}
