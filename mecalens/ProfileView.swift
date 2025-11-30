//
//  ProfileView.swift
//  mecaLens1
//
//  Profile Management Interface
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var theme: ThemeManager
    @StateObject private var userManager = UserManager.shared
    @ObservedObject private var languageManager = LanguageManager.shared
    @State private var profileImage: UIImage?
    @State private var showImagePicker = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var fullName: String = ""
    @Binding var showMenu: Bool
    @Environment(\.dismiss) var dismiss
    @FocusState private var isNameFieldFocused: Bool
    
    var body: some View {
        ZStack {
            theme.primaryGradient
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    HStack {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "arrow.left.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(theme.textPrimary)
                                .shadow(color: theme.shadowColor, radius: 3)
                        }
                        
                        Spacer()
                        
                        Text(languageManager.localized("profile"))
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                            .shadow(color: theme.shadowColor, radius: 2)
                        
                        Spacer()
                        
                        Image(systemName: "arrow.left.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.clear)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 20)
                    
                    // Profile Photo
                    VStack(spacing: 15) {
                        ZStack {
                            if let image = profileImage {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                Image(systemName: "person.circle.fill")
                                    .font(.system(size: 80))
                                    .foregroundColor(theme.primaryColor)
                            }
                        }
                        .frame(width: 120, height: 120)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(theme.primaryColor, lineWidth: 4)
                        )
                        .shadow(color: theme.shadowColor, radius: 15, x: 0, y: 8)
                        
                        Button {
                            showImagePicker = true
                        } label: {
                            HStack {
                                Image(systemName: "camera.fill")
                                Text(languageManager.localized("change_photo"))
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(theme.accentGradient)
                            .cornerRadius(12)
                            .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                        }
                    }
                    .padding(.top, 20)
                    
                    // User Info
                    VStack(spacing: 20) {
                        // Full Name
                        VStack(alignment: .leading, spacing: 8) {
                            Text(languageManager.localized("full_name"))
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(theme.textPrimary)
                            
                            ZStack(alignment: .leading) {
                                if fullName.isEmpty {
                                    Text("Utilisateur")
                                        .foregroundColor(theme.textSecondary)
                                        .padding()
                                }
                                TextField("", text: $fullName)
                                    .foregroundColor(theme.textPrimary)
                                    .focused($isNameFieldFocused)
                                    .padding()
                            }
                            .background(theme.surfaceColor)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(theme.borderColor, lineWidth: 1)
                            )
                        }
                        
                        // Email
                        VStack(alignment: .leading, spacing: 8) {
                            Text(languageManager.localized("email"))
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(theme.textPrimary)
                            
                            Text(userManager.currentUser?.email ?? "")
                                .foregroundColor(theme.textSecondary)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(theme.surfaceColor.opacity(0.5))
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Save Button
                    Button {
                        saveProfile()
                    } label: {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text(languageManager.localized("save"))
                        }
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(theme.accentGradient)
                        .cornerRadius(15)
                        .shadow(color: theme.shadowColor, radius: 10, x: 0, y: 5)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 30)
                }
            }
        }
        .sheet(isPresented: $showImagePicker) {
            ProfileImagePicker(image: $profileImage)
        }
        .onAppear {
            fullName = userManager.userFullName ?? ""
            // Load saved profile image if exists
            if let savedImage = loadProfileImage() {
                profileImage = savedImage
            }
        }
        .alert("Information", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func saveProfile() {
        // Save profile image
        if let image = profileImage {
            saveProfileImage(image)
        }
        
        // Update user name
        if !fullName.isEmpty {
            userManager.updateFullName(fullName)
        }
        
        // Return to dashboard
        dismiss()
    }
    
    private func saveProfileImage(_ image: UIImage) {
        if let data = image.jpegData(compressionQuality: 0.8) {
            UserDefaults.standard.set(data, forKey: "profileImage")
        }
    }
    
    private func loadProfileImage() -> UIImage? {
        if let data = UserDefaults.standard.data(forKey: "profileImage"),
           let image = UIImage(data: data) {
            return image
        }
        return nil
    }
}

// MARK: - Image Picker for Profile
struct ProfileImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ProfileImagePicker
        
        init(_ parent: ProfileImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.image = editedImage
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.image = originalImage
            }
            parent.dismiss()
        }
    }
}

