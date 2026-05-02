import SwiftUI
import PhotosUI

// MARK: - EditProfileView

struct EditProfileView: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore
    @StateObject private var userViewModel = UserViewModel()
    @Environment(\.dismiss) var dismiss

    // MARK: - Propietats

    @State private var name = ""
    @State private var email = ""
    @State private var university = ""
    @State private var degree: UserEntity.DegreeType = .bachelor

    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var imageChanged = false

    @State private var hasChanges = false
    @State private var showSaveConfirmation = false
    @State private var errorMessage = ""
    @State private var isLoading = true

    var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !email.trimmingCharacters(in: .whitespaces).isEmpty &&
        !university.trimmingCharacters(in: .whitespaces).isEmpty &&
        isValidEmail(email)
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            theme.palette.background.ignoresSafeArea()

            if isLoading {
                VStack(spacing: 12) {
                    ProgressView()
                        .tint(theme.palette.primaryOrange)
                    Text(languageStore.strings.loading_profile)
                        .font(.caption)
                        .foregroundStyle(theme.palette.textSecondary)
                }
            } else {
                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(languageStore.strings.edit_profile_title)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(theme.palette.textPrimary)

                        Text(languageStore.strings.edit_profile_subtitle)
                            .font(.footnote)
                            .foregroundStyle(theme.palette.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 20)

                    Divider()
                        .background(theme.palette.fieldBorder)

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 24) {
                            VStack(spacing: 16) {
                                ZStack {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [
                                                    theme.palette.primaryOrange,
                                                    theme.palette.primaryOrange.opacity(0.6)
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 100, height: 100)
                                        .overlay(
                                            Circle()
                                                .stroke(theme.palette.cardBackground, lineWidth: 4)
                                        )
                                        .shadow(color: theme.palette.primaryOrange.opacity(0.3), radius: 20, y: 10)

                                    if let selectedImage = selectedImage {
                                        Image(uiImage: selectedImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 92, height: 92)
                                            .clipShape(Circle())
                                    } else {
                                        Text(getInitials())
                                            .font(.system(size: 36, weight: .bold))
                                            .foregroundColor(.white)
                                    }

                                    VStack {
                                        Spacer()
                                        HStack {
                                            Spacer()
                                            PhotosPicker(selection: $selectedItem, matching: .images, photoLibrary: .shared()) {
                                                ZStack {
                                                    Circle()
                                                        .fill(theme.palette.primaryOrange)
                                                        .frame(width: 32, height: 32)

                                                    Image(systemName: "camera.fill")
                                                        .font(.system(size: 14))
                                                        .foregroundStyle(.white)
                                                }
                                            }
                                            .offset(x: -8, y: -8)
                                        }
                                    }
                                    .frame(width: 100, height: 100)
                                }

                                PhotosPicker(languageStore.strings.change_profile_photo, selection: $selectedItem, matching: .images, photoLibrary: .shared())
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(theme.palette.primaryOrange)
                            }
                            .frame(maxWidth: .infinity)

                            VStack(spacing: 16) {
                                FormField(
                                    title: languageStore.strings.full_name,
                                    placeholder: "Joan Garcia",
                                    text: $name,
                                    icon: "person.fill",
                                    keyboardType: .default,
                                    isOptional: false,
                                    isMultiline: false
                                )
                                .environmentObject(theme)
                                .onChange(of: name) { _, _ in hasChanges = true }

                                FormField(
                                    title: languageStore.strings.email_placeholder,
                                    placeholder: "joan@example.com",
                                    text: $email,
                                    icon: "envelope.fill",
                                    keyboardType: .emailAddress,
                                    isOptional: false,
                                    isMultiline: false
                                )
                                .environmentObject(theme)
                                .onChange(of: email) { _, _ in hasChanges = true }

                                FormField(
                                    title: languageStore.strings.university,
                                    placeholder: "UPC, UB, UAB...",
                                    text: $university,
                                    icon: "building.columns.fill",
                                    keyboardType: .default,
                                    isOptional: false,
                                    isMultiline: false
                                )
                                .environmentObject(theme)
                                .onChange(of: university) { _, _ in hasChanges = true }

                                VStack(alignment: .leading, spacing: 12) {
                                    Label {
                                        Text(languageStore.strings.degree_type)
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundStyle(theme.palette.textPrimary)
                                    } icon: {
                                        Image(systemName: "graduationcap.fill")
                                            .foregroundStyle(theme.palette.accent)
                                    }

                                    Picker("Degree", selection: $degree) {
                                        ForEach(UserEntity.DegreeType.allCases, id: \.self) { deg in
                                            Text(deg.displayName).tag(deg)
                                        }
                                    }
                                    .pickerStyle(.segmented)
                                    .onChange(of: degree) { _, _ in hasChanges = true }
                                }
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(theme.palette.cardBackground)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .stroke(theme.palette.fieldBorder, lineWidth: 1)
                                        )
                                )
                            }

                            if !errorMessage.isEmpty {
                                HStack(spacing: 8) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundStyle(.red)
                                    Text(errorMessage)
                                        .font(.caption)
                                        .foregroundStyle(.red)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(8)
                            }
                        }
                        .padding(20)
                    }

                    Spacer()

                    VStack(spacing: 12) {
                        Button(action: saveChanges) {
                            HStack {
                                if hasChanges {
                                    Image(systemName: "checkmark.circle.fill")
                                }
                                Text(hasChanges ? languageStore.strings.save_changes : languageStore.strings.no_changes)
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(
                                isFormValid && hasChanges ?
                                theme.palette.primaryOrange :
                                theme.palette.fieldBorder
                            )
                            .foregroundStyle(
                                isFormValid && hasChanges ?
                                .white :
                                theme.palette.textSecondary
                            )
                            .cornerRadius(12)
                        }
                        .disabled(!isFormValid || !hasChanges)

                        Button(action: { dismiss() }) {
                            Text(languageStore.strings.cancel)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(theme.palette.textSecondary)
                        }
                    }
                    .padding(20)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: selectedItem) { _, newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    selectedImage = image
                    imageChanged = true
                    hasChanges = true
                }
            }
        }
        .alert(languageStore.strings.changes_saved, isPresented: $showSaveConfirmation) {
            Button(languageStore.strings.ok) {
                dismiss()
            }
        } message: {
            Text(languageStore.strings.profile_updated_success)
        }
        .onAppear {
            loadUserData()
        }
    }

    // MARK: - Helpers

    private func loadUserData() {
        userViewModel.loadUser()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            if let user = userViewModel.user {
                name = user.name ?? ""
                email = user.email ?? ""
                university = user.university ?? ""
                degree = user.degreeEnum
                if let imageData = user.profileImageData {
                    selectedImage = UIImage(data: imageData)
                }
            }
            isLoading = false
            hasChanges = false
        }
    }

    private func getInitials() -> String {
        if name.isEmpty {
            return "ST"
        }
        let words = name.split(separator: " ")
        if words.count >= 2 {
            return "\(words[0].prefix(1))\(words[1].prefix(1))".uppercased()
        }
        return String(name.prefix(2)).uppercased()
    }

    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }

    private func saveChanges() {
        errorMessage = ""
        guard isValidEmail(email) else {
            errorMessage = languageStore.strings.reset_email_failed
            return
        }
        userViewModel.updateUserInfo(
            name: name,
            email: email,
            university: university,
            degree: degree.rawValue
        )
        if imageChanged, let imageData = selectedImage?.jpegData(compressionQuality: 0.8) {
            userViewModel.updateProfileImage(imageData)
        }
        showSaveConfirmation = true
        hasChanges = false
    }
}

#Preview {
    NavigationStack {
        EditProfileView()
            .environmentObject(StudIATaskTheme.shared)
            .environmentObject(LanguageStore())
    }
}
