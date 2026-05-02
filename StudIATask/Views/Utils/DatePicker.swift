import SwiftUI
import UIKit

// MARK: - GraphicalDatePicker

struct GraphicalDatePicker: UIViewRepresentable {
    @Binding var selection: Date
    var accentColor: UIColor = .systemOrange
    @Environment(\.colorScheme) private var colorScheme

    func makeUIView(context: Context) -> UIDatePicker {
        let picker = UIDatePicker()
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .inline
        picker.tintColor = accentColor
        picker.date = selection
        picker.overrideUserInterfaceStyle = (colorScheme == .dark) ? .dark : .light
        picker.addTarget(
            context.coordinator,
            action: #selector(Coordinator.dateChanged(_:)),
            for: .valueChanged
        )
        return picker
    }

    func updateUIView(_ uiView: UIDatePicker, context: Context) {
        if uiView.date != selection {
            uiView.date = selection
        }
        if uiView.tintColor != accentColor {
            uiView.tintColor = accentColor
        }
        let desiredStyle: UIUserInterfaceStyle = (colorScheme == .dark) ? .dark : .light
        if uiView.overrideUserInterfaceStyle != desiredStyle {
            uiView.overrideUserInterfaceStyle = desiredStyle
        }
        fixLabels(in: uiView)
    }

    private func fixLabels(in view: UIView) {
        for subview in view.subviews {
            if let label = subview as? UILabel {
                label.textColor = .label // adaptive system color
            }
            fixLabels(in: subview)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(selection: $selection) }

    class Coordinator: NSObject {
        var selection: Binding<Date>
        init(selection: Binding<Date>) { self.selection = selection }
        @objc func dateChanged(_ sender: UIDatePicker) { selection.wrappedValue = sender.date }
    }
}

// MARK: - TimePicker

struct TimePicker: UIViewRepresentable {
    @Binding var selection: Date
    var accentColor: UIColor = .systemOrange
    @Environment(\.colorScheme) private var colorScheme

    func makeUIView(context: Context) -> UIDatePicker {
        let picker = UIDatePicker()
        picker.datePickerMode = .time
        picker.preferredDatePickerStyle = .wheels
        picker.tintColor = accentColor
        picker.date = selection
        picker.overrideUserInterfaceStyle = (colorScheme == .dark) ? .dark : .light
        picker.addTarget(
            context.coordinator,
            action: #selector(Coordinator.dateChanged(_:)),
            for: .valueChanged
        )
        return picker
    }

    func updateUIView(_ uiView: UIDatePicker, context: Context) {
        if uiView.date != selection {
            uiView.setDate(selection, animated: false)
        }
        if uiView.tintColor != accentColor {
            uiView.tintColor = accentColor
        }
        let desiredStyle: UIUserInterfaceStyle = (colorScheme == .dark) ? .dark : .light
        if uiView.overrideUserInterfaceStyle != desiredStyle {
            uiView.overrideUserInterfaceStyle = desiredStyle
        }
        // Wheels sometimes keep stale label colors after theme changes
        fixLabels(in: uiView)
    }

    private func fixLabels(in view: UIView) {
        for subview in view.subviews {
            if let label = subview as? UILabel {
                label.textColor = .label // adaptive system color
            }
            fixLabels(in: subview)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(selection: $selection) }

    class Coordinator: NSObject {
        var selection: Binding<Date>
        init(selection: Binding<Date>) { self.selection = selection }
        @objc func dateChanged(_ sender: UIDatePicker) { selection.wrappedValue = sender.date }
    }
}
