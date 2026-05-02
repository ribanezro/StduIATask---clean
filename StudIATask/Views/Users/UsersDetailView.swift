import SwiftUI

// MARK: - UserDetailsView

/// Vista d'onboarding per recollir les dades bàsiques de l'usuari (nom, email, universitat, grau).
struct UserDetailsView: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var session: SessionViewModel
    @EnvironmentObject private var languageStore: LanguageStore
    @ObservedObject var userViewModel = UserViewModel()

    // MARK: - Propietats

    @State private var name = ""
    @State private var email = ""
    @State private var university = ""
    @State private var degree: UserEntity.DegreeType = .bachelor
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var errorMessage = ""

    @Environment(\.dismiss) var dismiss

    var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !email.trimmingCharacters(in: .whitespaces).isEmpty &&
        !university.trimmingCharacters(in: .whitespaces).isEmpty
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            theme.palette.background.ignoresSafeArea()

            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(languageStore.strings.complete_profile_title)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(theme.palette.textPrimary)

                    Text(languageStore.strings.complete_profile_subtitle)
                        .font(.footnote)
                        .foregroundStyle(theme.palette.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 20)

                Divider()
                    .background(theme.palette.fieldBorder)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 20) {
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(theme.palette.cardBackground)
                                    .overlay(
                                        Circle()
                                            .stroke(theme.palette.fieldBorder, lineWidth: 2)
                                    )

                                if let selectedImage = selectedImage {
                                    Image(uiImage: selectedImage)
                                        .resizable()
                                        .scaledToFill()
                                        .clipShape(Circle())
                                } else {
                                    VStack(spacing: 8) {
                                        Image(systemName: "camera.fill")
                                            .font(.system(size: 24))
                                            .foregroundStyle(theme.palette.primaryOrange)
                                        Text(languageStore.strings.add_photo)
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(theme.palette.textSecondary)
                                    }
                                }
                            }
                            .frame(width: 120, height: 120)
                            .onTapGesture { showImagePicker = true }

                            Button(action: { showImagePicker = true }) {
                                Text(languageStore.strings.change_photo)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(theme.palette.primaryOrange)
                            }
                        }
                        .frame(maxWidth: .infinity)

                        VStack(alignment: .leading, spacing: 6) {
                            Text(languageStore.strings.full_name)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(theme.palette.textPrimary)

                            TextField("Joan Garcia", text: $name)
                                .styledTextField(theme: theme, isFocused: !name.isEmpty)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text(languageStore.strings.email_placeholder)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(theme.palette.textPrimary)

                            TextField("joan@example.com", text: $email)
                                .styledTextField(theme: theme, isFocused: !email.isEmpty)
                                .keyboardType(.emailAddress)
                                .textContentType(.emailAddress)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text(languageStore.strings.university)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(theme.palette.textPrimary)

                            TextField("UPC, UB, UAB...", text: $university)
                                .styledTextField(theme: theme, isFocused: !university.isEmpty)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text(languageStore.strings.degree_type)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(theme.palette.textPrimary)

                            Picker("Degree", selection: $degree) {
                                ForEach(UserEntity.DegreeType.allCases, id: \.self) { deg in
                                    Text(deg.displayName).tag(deg)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                    }
                    .padding(20)
                }

                Spacer()

                VStack(spacing: 12) {
                    if !errorMessage.isEmpty {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.circle.fill")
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

                    Button(action: continueToNextStep) {
                        Text(languageStore.strings.continue_text)
                            .font(.system(size: 16, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(isFormValid ? theme.palette.primaryOrange : theme.palette.primaryOrange.opacity(0.5))
                            .foregroundStyle(.white)
                            .cornerRadius(12)
                    }
                    .disabled(!isFormValid)
                }
                .padding(20)
            }
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $selectedImage)
        }
    }

    // MARK: - Accions

    private func continueToNextStep() {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)

        guard emailPredicate.evaluate(with: email) else {
            errorMessage = languageStore.strings.reset_email_failed
            return
        }

        if let imageData = selectedImage?.jpegData(compressionQuality: 0.8) {
            userViewModel.createOrUpdateUser(
                name: name, email: email, university: university,
                degree: degree.rawValue, language: "ca", darkMode: false, notificationsEnabled: true
            )
            userViewModel.updateProfileImage(imageData)
        } else {
            userViewModel.createOrUpdateUser(
                name: name, email: email, university: university,
                degree: degree.rawValue, language: "ca", darkMode: false, notificationsEnabled: true
            )
        }

        session.onboardingStep = .availability
    }
}

// MARK: - ImagePicker

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.image = image
            }
            parent.dismiss()
        }
    }
}

// MARK: - Extensió de camp de text estilitzat

extension View {
    func styledTextField(theme: StudIATaskTheme, isFocused: Bool) -> some View {
        self
            .padding(12)
            .background(theme.palette.cardBackground)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isFocused ? theme.palette.primaryOrange : theme.palette.fieldBorder, lineWidth: 1.5)
            )
            .cornerRadius(8)
    }
}

#Preview {
    UserDetailsView()
        .environmentObject(StudIATaskTheme.shared)
        .environmentObject(SessionViewModel())
        .environmentObject(LanguageStore())
}
