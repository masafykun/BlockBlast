import SwiftUI

struct PieceTrayView: View {
    @ObservedObject var vm: GameViewModel
    let cellSize: CGFloat
    let onDragChanged: (Int, CGPoint) -> Void
    let onDragEnded: (Int) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<3, id: \.self) { i in
                Group {
                    if let piece = vm.pieces[i] {
                        DraggablePieceSlot(
                            piece: piece,
                            index: i,
                            cellSize: cellSize * 0.72,
                            isDraggingThis: vm.draggingPieceIndex == i,
                            onDragChanged: onDragChanged,
                            onDragEnded: onDragEnded
                        )
                    } else {
                        Color.clear.frame(height: 90)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(white: 0.12))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color(white: 0.22), lineWidth: 1)
                )
        )
    }
}

struct DraggablePieceSlot: View {
    let piece: BlockShape
    let index: Int
    let cellSize: CGFloat
    let isDraggingThis: Bool
    let onDragChanged: (Int, CGPoint) -> Void
    let onDragEnded: (Int) -> Void

    @GestureState private var dragState: CGPoint? = nil

    var body: some View {
        BlockShapeView(shape: piece, cellSize: cellSize)
            .scaleEffect(isDraggingThis ? 0.85 : 1.0)
            .opacity(isDraggingThis ? 0.35 : 1.0)
            .animation(.spring(duration: 0.2), value: isDraggingThis)
            .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .global)
                    .updating($dragState) { value, state, _ in
                        state = value.location
                    }
                    .onChanged { value in
                        onDragChanged(index, value.location)
                    }
                    .onEnded { _ in
                        onDragEnded(index)
                    }
            )
    }
}
