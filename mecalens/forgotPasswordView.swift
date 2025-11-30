//
//  forgotPasswordView.swift
//  mecaLens1
//
//  Created by mac01L04 on 12/11/2025.
//

import SwiftUI

struct ForgotPasswordView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var theme: ThemeManager
    @State private var email = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var isLoading = false
    @FocusState private var focusedField: Field?
    @StateObject private var userManager = UserManager.shared

    private enum Field {
        case email
    }

    var body: some View {
        NavigationView {
            ZStack {
                // même gradient que ContentView
                theme.primaryGradient
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 28) {
                        Spacer().frame(height: 40)

                        // Logo + titre (stylé comme ContentView)
                        VStack(spacing: 12) {
                            Image(systemName: "lock.rotation")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 95, height: 95)
                                .foregroundColor(.white)

                            Text("Réinitialiser le mot de passe")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                        .padding(.bottom, 6)

                        Text("Entrez votre adresse e-mail pour recevoir un lien de réinitialisation")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 36)

                        // Champ Email (même style que Login)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email")
                                .foregroundColor(.white)
                                .fontWeight(.semibold)

                            HStack(spacing: 12) {
                                Image(systemName: "envelope.fill")
                                    .foregroundColor(.gray)
                                    .frame(width: 20)

                                TextField("Entrez votre email", text: $email)
                                    .focused($focusedField, equals: .email)
                                    .keyboardType(.emailAddress)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled(true)
                                    .submitLabel(.done)
                                    .onSubmit {
                                        Task {
                                            await sendReset()
                                        }
                                    }
                            }
                            .padding()
                            .background(theme.surfaceColor)
                            .cornerRadius(10)
                            .shadow(color: .gray.opacity(0.18), radius: 5)
                        }
                        .padding(.horizontal, 30)

                        // Bouton envoyer (bleu comme SignUp)
                        Button {
                            focusedField = nil
                            Task {
                                await sendReset()
                            }
                        } label: {
                            HStack {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                }
                                Text(isLoading ? "Envoi..." : "Envoyer le lien")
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
            .alert("Réinitialisation", isPresented: $showAlert) {
                Button("OK") {
                    if !isLoading {
                        dismiss()
                    }
                }
            } message: {
                Text(alertMessage)
            }
            .onTapGesture {
                focusedField = nil
            }
        }
    }

    private func sendReset() async {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            await MainActor.run {
                alertMessage = "Veuillez entrer votre adresse email"
                showAlert = true
            }
            return
        }
        
        await MainActor.run {
            isLoading = true
        }
        
        // Appel au backend pour réinitialiser le mot de passe
        let success = await userManager.forgotPassword(email: trimmed)
        
        await MainActor.run {
            isLoading = false
            
            if success {
                alertMessage = "Si un compte existe pour \(trimmed), vous recevrez un e-mail avec les instructions de réinitialisation."
            } else {
                alertMessage = userManager.errorMessage ?? "Erreur lors de l'envoi. Veuillez réessayer."
            }
            
            showAlert = true
        }
    }
}

