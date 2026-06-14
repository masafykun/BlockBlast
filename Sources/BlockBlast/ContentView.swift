import SwiftUI

struct ContentView: View {
    @StateObject private var vm = GameViewModel()

    // Grid frame in global coordinate space, used for drag-to-grid math
    @State private var gridGlobalFrame: CGRect = .zero

    let cellSize: CGFloat = 34

    // Current target grid cell while dragging
    var targetCell: (row: Int, col: Int)? {
        guard let idx = vm.draggingPieceIndex, let piece = vm.pieces[idx] else { return nil }
        let pos = vm.dragGlobalPosition
        // Piece appears above finger: bottom of piece tracks finger
        let pieceW = CGFloat(piece.width) * cellSize
        let pieceH = CGFloat(piece.height) * cellSize
        let topLeftX = pos.x - pieceW / 2
        let topLeftY = pos.y - pieceH - 20  // 20pt gap above finger
        let col = Int((topLeftX - gridGlobalFrame.minX) / cellSize)
        let row = Int((topLeftY - gridGlobalFrame.minY) / cellSize)
        return (row, col)
    }

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color(red: 0.05, green: 0.05, blue: 0.15),
                         Color(red: 0.08, green: 0.08, blue: 0.20)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 12) {
                headerView

                // Grid with global frame tracking
                GameGridView(vm: vm, cellSize: cellSize)
                    .background(
                        GeometryReader { geo in
                            Color.clear
                                .onAppear {
                                    gridGlobalFrame = geo.frame(in: .global)
                                }
                                .onChange(of: geo.frame(in: .global)) { _, frame in
                                    gridGlobalFrame = frame
                                }
                        }
                    )

                Spacer(minLength: 8)

                PieceTrayView(
                    vm: vm,
                    cellSize: cellSize,
                    onDragChanged: { idx, globalPos in
                        vm.draggingPieceIndex = idx
                        vm.dragGlobalPosition = globalPos
                        if let cell = targetCell {
                            vm.updatePreview(pieceIndex: idx, atRow: cell.row, atCol: cell.col)
                        }
                    },
                    onDragEnded: { idx in
                        if let cell = targetCell {
                            vm.dropPiece(index: idx, atRow: cell.row, atCol: cell.col)
                        }
                        vm.clearPreview()
                        vm.draggingPieceIndex = nil
                    }
                )
                .padding(.bottom, 16)
            }
            .padding(.horizontal, 12)

            // Floating piece overlay during drag
            if let idx = vm.draggingPieceIndex, let piece = vm.pieces[idx] {
                let isValid = targetCell.map {
                    vm.canPlace(piece, atRow: $0.row, atCol: $0.col)
                } ?? false

                BlockShapeView(shape: piece, cellSize: cellSize, dimmed: !isValid)
                    .position(
                        x: vm.dragGlobalPosition.x,
                        y: vm.dragGlobalPosition.y
                            - CGFloat(piece.height) * cellSize / 2
                            - 20
                    )
                    .allowsHitTesting(false)
                    .animation(.none, value: vm.dragGlobalPosition)
            }

            // Game over overlay
            if vm.isGameOver {
                GameOverView(score: vm.score, onRestart: { vm.reset() })
            }
        }
    }

    var headerView: some View {
        HStack(alignment: .center) {
            Text("Block Blast!")
                .font(.system(size: 24, weight: .black, design: .rounded))
                .foregroundStyle(.white)

            Spacer()

            VStack(alignment: .trailing, spacing: 0) {
                Text("SCORE")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white.opacity(0.6))
                Text("\(vm.score)")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText(countsDown: false))
                    .animation(.spring(duration: 0.3), value: vm.score)
            }
        }
        .padding(.top, 8)
    }
}

// MARK: - Block Shape Renderer (shared by tray + overlay)

struct BlockShapeView: View {
    let shape: BlockShape
    let cellSize: CGFloat
    var dimmed: Bool = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
                .frame(
                    width: CGFloat(shape.width) * cellSize,
                    height: CGFloat(shape.height) * cellSize
                )

            ForEach(Array(shape.cells.enumerated()), id: \.offset) { _, cell in
                RoundedRectangle(cornerRadius: cellSize * 0.18)
                    .fill(shape.color.opacity(dimmed ? 0.45 : 1.0))
                    .overlay(
                        RoundedRectangle(cornerRadius: cellSize * 0.18)
                            .fill(
                                LinearGradient(
                                    colors: [.white.opacity(0.3), .clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: cellSize * 0.18)
                            .stroke(shape.color.opacity(0.6), lineWidth: 1)
                    )
                    .frame(width: cellSize - 2, height: cellSize - 2)
                    .offset(
                        x: CGFloat(cell.col) * cellSize + 1,
                        y: CGFloat(cell.row) * cellSize + 1
                    )
            }
        }
    }
}

// MARK: - Game Over

struct GameOverView: View {
    let score: Int
    let onRestart: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.75).ignoresSafeArea()

            VStack(spacing: 24) {
                Text("Game Over")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                VStack(spacing: 4) {
                    Text("SCORE")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.white.opacity(0.6))
                    Text("\(score)")
                        .font(.system(size: 52, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(colors: [.yellow, .orange], startPoint: .top, endPoint: .bottom)
                        )
                }

                Button(action: onRestart) {
                    Text("Play Again")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.yellow)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color(white: 0.12))
            )
            .padding(.horizontal, 32)
        }
        .transition(.opacity.combined(with: .scale))
    }
}
