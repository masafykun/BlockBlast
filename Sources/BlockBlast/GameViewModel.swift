import SwiftUI
import Combine

class GameViewModel: ObservableObject {
    static let gridSize = 10

    @Published var grid: [[Color?]] = Array(
        repeating: Array(repeating: nil, count: gridSize),
        count: gridSize
    )
    @Published var pieces: [BlockShape?] = [nil, nil, nil]
    @Published var score: Int = 0
    @Published var combo: Int = 0
    @Published var isGameOver: Bool = false

    // Drag state
    @Published var previewCells: Set<String> = []
    @Published var previewValid: Bool = false
    @Published var previewColor: Color = .white

    // Global drag position (set by piece views)
    @Published var draggingPieceIndex: Int? = nil
    @Published var dragGlobalPosition: CGPoint = .zero

    init() {
        refillPieces()
    }

    // MARK: - Piece Management

    func refillPieces() {
        for i in pieces.indices where pieces[i] == nil {
            pieces[i] = BlockShape.random()
        }
    }

    // MARK: - Placement

    func canPlace(_ shape: BlockShape, atRow row: Int, atCol col: Int) -> Bool {
        for cell in shape.cells {
            let r = row + cell.row
            let c = col + cell.col
            guard r >= 0, r < Self.gridSize, c >= 0, c < Self.gridSize else { return false }
            guard grid[r][c] == nil else { return false }
        }
        return true
    }

    @discardableResult
    func dropPiece(index: Int, atRow row: Int, atCol col: Int) -> Bool {
        guard let piece = pieces[index], canPlace(piece, atRow: row, atCol: col) else {
            return false
        }
        for cell in piece.cells {
            grid[row + cell.row][col + cell.col] = piece.color
        }
        pieces[index] = nil
        clearLines(for: piece, placedAtRow: row, atCol: col)

        // Refill if all 3 used
        if pieces.allSatisfy({ $0 == nil }) {
            refillPieces()
        }

        if !hasPossibleMove() {
            isGameOver = true
        }
        return true
    }

    // MARK: - Line Clearing

    private func clearLines(for piece: BlockShape, placedAtRow baseRow: Int, atCol baseCol: Int) {
        var rowsToClear = Set<Int>()
        var colsToClear = Set<Int>()

        // Only check rows/cols touched by the placed piece
        let affectedRows = Set(piece.cells.map { baseRow + $0.row })
        let affectedCols = Set(piece.cells.map { baseCol + $0.col })

        for r in affectedRows where grid[r].allSatisfy({ $0 != nil }) {
            rowsToClear.insert(r)
        }
        for c in affectedCols where (0..<Self.gridSize).allSatisfy({ grid[$0][c] != nil }) {
            colsToClear.insert(c)
        }

        guard !rowsToClear.isEmpty || !colsToClear.isEmpty else {
            combo = 0
            return
        }

        combo += 1
        var cleared = 0

        for r in rowsToClear {
            for c in 0..<Self.gridSize { grid[r][c] = nil }
            cleared += Self.gridSize
        }
        for c in colsToClear {
            for r in 0..<Self.gridSize { grid[r][c] = nil }
            cleared += Self.gridSize
        }

        let lineBonus = (rowsToClear.count + colsToClear.count) > 1 ? 150 : 0
        let comboBonus = combo > 1 ? combo * 50 : 0
        score += cleared * 10 + lineBonus + comboBonus
    }

    // MARK: - Game Over Check

    func hasPossibleMove() -> Bool {
        for piece in pieces.compactMap({ $0 }) {
            for r in 0..<Self.gridSize {
                for c in 0..<Self.gridSize {
                    if canPlace(piece, atRow: r, atCol: c) { return true }
                }
            }
        }
        return false
    }

    // MARK: - Preview

    func updatePreview(pieceIndex: Int, atRow row: Int, atCol col: Int) {
        guard let piece = pieces[pieceIndex] else {
            clearPreview(); return
        }
        previewColor = piece.color
        previewValid = canPlace(piece, atRow: row, atCol: col)
        previewCells = Set(piece.cells.map { "\(row + $0.row),\(col + $0.col)" })
    }

    func clearPreview() {
        previewCells = []
        previewValid = false
    }

    // MARK: - Reset

    func reset() {
        grid = Array(repeating: Array(repeating: nil, count: Self.gridSize), count: Self.gridSize)
        pieces = [nil, nil, nil]
        score = 0
        combo = 0
        isGameOver = false
        refillPieces()
    }
}
