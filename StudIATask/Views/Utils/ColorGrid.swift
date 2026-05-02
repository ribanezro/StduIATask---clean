import SwiftUI

// MARK: - ColorGrid

struct ColorGrid: View {
    let colors: [Color]
    @Binding var selectedColor: Color
    let onCustomTap: () -> Void
    
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 6)
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(colors.indices, id: \.self) { index in
                ColorCircle(
                    color: colors[index],
                    isSelected: selectedColor == colors[index]
                ) {
                    selectedColor = colors[index]
                }
            }
            
            CustomColorCircle(
                isCustomSelected: !colors.contains(selectedColor),
                customColor: selectedColor,
                onTap: onCustomTap
            )
        }
    }
}
