import SwiftUI

// MARK: - Color+Hex

extension Color {
    // Best-effort conversion; iOS path uses UIKit for accuracy
    func toHex() -> String {
        #if canImport(UIKit)
        guard let components = UIColor(self).cgColor.components,
              components.count >= 3 else {
            return "#0066FF"
        }
        let r = Int(components[0] * 255)
        let g = Int(components[1] * 255)
        let b = Int(components[2] * 255)
        return String(format: "#%02X%02X%02X", r, g, b)
        #else
        return "#0066FF"
        #endif
    }

    // Non-optional: prefers UIKit parsing, then manual fallback, then #0066FF
    init(hex: String) {
        let trimmed = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        let value = trimmed.isEmpty ? "#0066FF" : trimmed

        #if canImport(UIKit)
        if let uiColor = UIColor(hex: value) {
            self = Color(uiColor)
            return
        }
        #endif

        var hexString = value.uppercased()
        if hexString.hasPrefix("#") {
            hexString.removeFirst()
        }

        var rgba: UInt64 = 0
        guard Scanner(string: hexString).scanHexInt64(&rgba) else {
            self = Color(red: 0.0, green: 0.4, blue: 1.0)
            return
        }

        let r, g, b, a: Double
        switch hexString.count {
        case 3:
            r = Double((rgba & 0xF00) >> 8) / 15.0
            g = Double((rgba & 0x0F0) >> 4) / 15.0
            b = Double(rgba & 0x00F) / 15.0
            a = 1.0
        case 6:
            r = Double((rgba & 0xFF0000) >> 16) / 255.0
            g = Double((rgba & 0x00FF00) >> 8) / 255.0
            b = Double(rgba & 0x0000FF) / 255.0
            a = 1.0
        case 8:
            r = Double((rgba & 0xFF000000) >> 24) / 255.0
            g = Double((rgba & 0x00FF0000) >> 16) / 255.0
            b = Double((rgba & 0x0000FF00) >> 8) / 255.0
            a = Double(rgba & 0x000000FF) / 255.0
        default:
            self = Color(red: 0.0, green: 0.4, blue: 1.0)
            return
        }

        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }

    init(hexOptional hex: String?) {
        let value = (hex?.isEmpty == false) ? hex! : "#0066FF"
        self.init(hex: value)
    }
}

#if canImport(UIKit)
import UIKit

// MARK: - UIColor+Hex

extension UIColor {
    // Failable helper used by Color(hex:) — UIKit parses colors more reliably than manual parsing
    convenience init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        let length = hexSanitized.count
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 1.0

        if length == 6 {
            r = CGFloat((rgb & 0xFF0000) >> 16) / 255
            g = CGFloat((rgb & 0x00FF00) >> 8) / 255
            b = CGFloat(rgb & 0x0000FF) / 255
        } else if length == 8 {
            r = CGFloat((rgb & 0xFF000000) >> 24) / 255
            g = CGFloat((rgb & 0x00FF0000) >> 16) / 255
            b = CGFloat((rgb & 0x0000FF00) >> 8) / 255
            a = CGFloat(rgb & 0x000000FF) / 255
        } else {
            return nil
        }
        self.init(red: r, green: g, blue: b, alpha: a)
    }
}
#endif
