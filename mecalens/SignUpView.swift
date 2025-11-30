//
//  SignUpView.swift
//  mecaLens1
//
//  Created by mac01L04 on 12/11/2025.
//

import SwiftUI

struct SignUpView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var theme: ThemeManager
    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var showPassword = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var isLoading = false
    @FocusState private var focusedField: Field?
    @StateObject private var userManager = UserManager.shared

    enum Field {
        case fullName, email, password, confirmPassword
    }

    var body: some View {
        NavigationView {
            ZStack {
                // même gradient que ContentView
                theme.primaryGradient
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        Spacer().frame(height: 28)

                        // Logo + titre
                        VStack(spacing: 10) {
                            Image(systemName: "person.badge.plus.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 90, height: 90)
                                .foregroundColor(.white)

                            Text("Créer un compte")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                        .padding(.bottom, 6)

                        // Formulaire (mêmes styles que ContentView)
                        VStack(spacing: 18) {
                            // Full name
                            groupedField(label: "Nom complet", systemIcon: "person.fill") {
                                TextField("Entrez votre nom", text: $fullName)
                                    .focused($focusedField, equals: .fullName)
                                    .autocorrectionDisabled(true)
                                    .submitLabel(.next)
                                    .onSubmit { focusedField = .email }
                            }

                            // Email
                            groupedField(label: "Email", systemIcon: "envelope.fill") {
                                TextField("Entrez votre email", text: $email)
                                    .focused($focusedField, equals: .email)
                                    .keyboardType(.emailAddress)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled(true)
                                    .submitLabel(.next)
                                    .onSubmit { focusedField = .password }
                            }

                            // Password
                            groupedField(label: "Mot de passe", systemIcon: "lock.fill") {
                                HStack(spacing: 12) {
                                    if showPassword {
                                        TextField("Entrez votre mot de passe", text: $password)
                                            .focused($focusedField, equals: .password)
                                            .textInputAutocapitalization(.never)
                                            .autocorrectionDisabled(true)
                                            .submitLabel(.next)
                                            .onSubmit { focusedField = .confirmPassword }
                                    } else {
                                        SecureField("Entrez votre mot de passe", text: $password)
                                            .focused($focusedField, equals: .password)
                                            .submitLabel(.next)
                                            .onSubmit { focusedField = .confirmPassword }
                                    }

                                    Button {
                                        showPassword.toggle()
                                    } label: {
                                        Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                            .foregroundColor(.gray)
                                    }
                                }
                            }

                            // Confirm password
                            groupedField(label: "Confirmer le mot de passe", systemIcon: "lock.fill") {
                                SecureField("Confirmez votre mot de passe", text: $confirmPassword)
                                    .focused($focusedField, equals: .confirmPassword)
                                    .submitLabel(.done)
                                    .onSubmit {
                                        focusedField = nil
                                        Task {
                                            await signUpAction()
                                        }
                                    }
                            }
                        }
                        .padding(.horizontal, 30)

                        // Bouton S'inscrire (bleu)
                        Button {
                            focusedField = nil
                            Task {
                                await signUpAction()
                            }
                        } label: {
                            HStack {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                }
                                Text(isLoading ? "Inscription..." : "S'inscrire")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(theme.accentGradient)
                            .cornerRadius(10)
                        }
                        .disabled(isLoading)
                        .opacity(isLoading ? 0.6 : 1.0)
                        .padding(.horizontal, 30)

                        // Lien "Vous avez déjà un compte ? Se connecter"
                        HStack {
                            Text("Vous avez déjà un compte?")
                                .foregroundColor(.white.opacity(0.9))
                            Button {
                                dismiss()
                            } label: {
                                Text("Se connecter")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .underline()
                            }
                        }
                        .padding(.bottom, 36)

                        Spacer()
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Annuler") { dismiss() }
                        .foregroundColor(.white)
                }
            }
            .alert("Inscription", isPresented: $showAlert) {
                Button("OK") {
                    if alertMessage.contains("réussie") {
                        dismiss()
                    }
                }
            } message: {
                Text(alertMessage)
            }
            .onTapGesture { focusedField = nil }
        }
    }

    // MARK: - Helpers

    // Reusable grouped field view to match ContentView's style
    @ViewBuilder
    private func groupedField<Content: View>(label: String, systemIcon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .fontWeight(.semibold)
                .foregroundColor(.white)

            HStack(spacing: 12) {
                Image(systemName: systemIcon)
                    .foregroundColor(.gray)
                    .frame(width: 20)

                content()
            }
            .padding()
            .background(theme.surfaceColor)
            .cornerRadius(10)
            .shadow(color: .gray.opacity(0.18), radius: 5)
        }
    }

    private func signUpAction() async {
        guard !fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            await MainActor.run {
                alertMessage = "Veuillez entrer votre nom"
                showAlert = true
            }
            return
        }
        guard !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            await MainActor.run {
                alertMessage = "Veuillez entrer votre email"
                showAlert = true
            }
            return
        }
        guard !password.isEmpty else {
            await MainActor.run {
                alertMessage = "Veuillez entrer un mot de passe"
                showAlert = true
            }
            return
        }
        guard password == confirmPassword else {
            await MainActor.run {
                alertMessage = "Les mots de passe ne correspondent pas"
                showAlert = true
            }
            return
        }
        guard password.count >= 6 else {
            await MainActor.run {
                alertMessage = "Le mot de passe doit contenir au moins 6 caractères"
                showAlert = true
            }
            return
        }

        await MainActor.run {
            isLoading = true
        }
        
        // Enregistre l'utilisateur avec le backend
        let success = await userManager.registerUser(email: email, password: password, fullName: fullName)
        
        await MainActor.run {
            isLoading = false
            
            if success {
                alertMessage = "✅ Inscription réussie! Bienvenue \(fullName)\nVous pouvez maintenant vous connecter avec:\nEmail: \(email)"
            } else {
                alertMessage = userManager.errorMessage ?? "❌ Erreur lors de l'inscription. Veuillez réessayer."
            }
            
            showAlert = true
        }
    }
}

