import SwiftUI

// MARK: - CustomColorCircle

struct CustomColorCircle: View {
    let isCustomSelected: Bool
    let customColor: Color
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                if isCustomSelected {
                    Circle()
                        .fill(customColor)
                        .frame(width: 44, height: 44)
                    
                    Circle()
                        .stroke(Color(red: 0.349, green: 0.161, blue: 0.078), lineWidth: 3)
                    
                    Image(systemName: "checkmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                } else {
                    Circle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 44, height: 44)
                    
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [.red, .orange, .yellow, .green, .blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                    
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.gray)
                }
            }
        }
        .buttonStyle(.plain)
    }
}
