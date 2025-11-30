//
//  SettingsView.swift
//  mecaLens1
//
//  Created by mac01L04 on 12/11/2025.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var theme: ThemeManager
    @ObservedObject private var languageManager = LanguageManager.shared
    @StateObject private var userManager = UserManager.shared
    @State private var showLogoutAlert = false
    @State private var showEmailChange = false
    @State private var showPasswordChange = false
    @State private var showLanguageSelection = false
    @Binding var selectedTab: DashboardView.TabItem
    
    var body: some View {
        ZStack {
            // Background gradient
            theme.primaryGradient
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Button {
                            withAnimation {
                                selectedTab = .home
                            }
                        } label: {
                            Image(systemName: "arrow.left.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(theme.textPrimary)
                                .shadow(color: theme.shadowColor, radius: 3)
                        }
                        
                        Spacer()
                        
                        Text("Paramètres")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                            .shadow(color: theme.shadowColor, radius: 2)
                        
                        Spacer()
                        
                        // Espace pour équilibrer
                        Image(systemName: "arrow.left.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.clear)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 25)
                    
                    VStack(spacing: 20) {
                        // Section Profil
                        SettingsSection(title: "Profil") {
                            VStack(spacing: 0) {
                                // Avatar et nom
                                VStack(spacing: 12) {
                                    ZStack {
                                        Circle()
                                            .fill(
                                                LinearGradient(
                                                    gradient: Gradient(colors: [Color.white.opacity(0.3), Color.white.opacity(0.1)]),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .frame(width: 80, height: 80)
                                        
                                        Image(systemName: "person.fill")
                                            .font(.system(size: 40))
                                            .foregroundColor(.white)
                                    }
                                    
                                    Text(userManager.userFullName ?? userManager.currentUser?.email ?? "Utilisateur")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.white)
                                    
                                    if let email = userManager.currentUser?.email {
                                        Text(email)
                                            .font(.system(size: 14))
                                            .foregroundColor(.white.opacity(0.8))
                                    }
                                }
                                .padding(.vertical, 20)
                            }
                        }
                        
                        // Section Compte
                        SettingsSection(title: "Compte") {
                            VStack(spacing: 0) {
                                SettingsRow(
                                    icon: "envelope.fill",
                                    title: "Email",
                                    subtitle: userManager.currentUser?.email ?? "Non défini",
                                    action: {
                                        showEmailChange = true
                                    }
                                )
                                
                                Divider()
                                    .background(theme.borderColor)
                                    .padding(.leading, 60)
                                
                                SettingsRow(
                                    icon: "lock.fill",
                                    title: "Mot de passe",
                                    subtitle: "••••••••",
                                    action: {
                                        showPasswordChange = true
                                    }
                                )
                                
                                Divider()
                                    .background(theme.borderColor)
                                    .padding(.leading, 60)
                                
                                SettingsRow(
                                    icon: "rectangle.portrait.and.arrow.right",
                                    title: "Déconnexion",
                                    subtitle: nil,
                                    isDestructive: true,
                                    action: {
                                        showLogoutAlert = true
                                    }
                                )
                            }
                        }
                        
                        // Section Préférences
                        SettingsSection(title: "Préférences") {
                            VStack(spacing: 0) {
                                SettingsToggleRow(
                                    icon: "moon.fill",
                                    title: "Mode sombre",
                                    isOn: $theme.isDarkMode
                                )
                                
                                Divider()
                                    .background(theme.borderColor)
                                    .padding(.leading, 60)
                                
                                SettingsRow(
                                    icon: "globe",
                                    title: languageManager.localized("language"),
                                    subtitle: languageManager.selectedLanguage,
                                    action: {
                                        showLanguageSelection = true
                                    }
                                )
                            }
                        }
                        
                        // Section Support et À propos
                        SettingsSection(title: "Support et À propos") {
                            VStack(spacing: 0) {
                                SettingsRow(
                                    icon: "questionmark.circle.fill",
                                    title: "Contacter le support",
                                    subtitle: nil,
                                    action: {
                                        // Action pour contacter le support
                                    }
                                )
                                
                                Divider()
                                    .background(theme.borderColor)
                                    .padding(.leading, 60)
                                
                                SettingsRow(
                                    icon: "doc.text.fill",
                                    title: "Conditions d'utilisation",
                                    subtitle: nil,
                                    action: {
                                        // Action pour voir les conditions
                                    }
                                )
                                
                                Divider()
                                    .background(theme.borderColor)
                                    .padding(.leading, 60)
                                
                                SettingsRow(
                                    icon: "info.circle.fill",
                                    title: "Version",
                                    subtitle: getAppVersion(),
                                    action: nil
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
        }
        .alert("Déconnexion", isPresented: $showLogoutAlert) {
            Button("Annuler", role: .cancel) { }
            Button("Déconnexion", role: .destructive) {
                logout()
            }
        } message: {
            Text("Êtes-vous sûr de vouloir vous déconnecter ?")
        }
        .sheet(isPresented: $showEmailChange) {
            ChangeEmailView()
                .environmentObject(theme)
        }
        .sheet(isPresented: $showPasswordChange) {
            ChangePasswordView()
                .environmentObject(theme)
        }
        .sheet(isPresented: $showLanguageSelection) {
            LanguageSelectionView()
                .environmentObject(theme)
        }
    }
    
    private func logout() {
        userManager.logout()
        // Retourner au dashboard (qui redirigera vers login)
        selectedTab = .home
    }
    
    private func getAppVersion() -> String {
        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String,
           let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String {
            return "\(version) (\(build))"
        }
        return "1.0.0"
    }
}

// MARK: - Settings Section
struct SettingsSection<Content: View>: View {
    @EnvironmentObject var theme: ThemeManager
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(theme.textPrimary.opacity(0.9))
                .padding(.horizontal, 4)
                .padding(.bottom, 4)
            
            content
                .background(theme.cardColor)
                .cornerRadius(15)
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(theme.borderColor, lineWidth: 1)
                )
                .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 2)
        }
    }
}

// MARK: - Settings Row
struct SettingsRow: View {
    @EnvironmentObject var theme: ThemeManager
    let icon: String
    let title: String
    let subtitle: String?
    var isDestructive: Bool = false
    let action: (() -> Void)?
    
    var body: some View {
        Button {
            action?()
        } label: {
            HStack(spacing: 15) {
                // Icône
                ZStack {
                    Circle()
                        .fill(
                            isDestructive ?
                            theme.errorColor.opacity(0.2) :
                            theme.primaryColor.opacity(0.2)
                        )
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundColor(isDestructive ? theme.errorColor : theme.primaryColor)
                }
                
                // Texte
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(isDestructive ? theme.errorColor : theme.textPrimary)
                    
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.system(size: 13))
                            .foregroundColor(theme.textSecondary)
                    }
                }
                
                Spacer()
                
                // Chevron (si action disponible)
                if action != nil {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(theme.textSecondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Settings Toggle Row
struct SettingsToggleRow: View {
    @EnvironmentObject var theme: ThemeManager
    let icon: String
    let title: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack(spacing: 15) {
            // Icône
            ZStack {
                Circle()
                    .fill(theme.primaryColor.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(theme.primaryColor)
            }
            
            // Texte
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(theme.textPrimary)
            
            Spacer()
            
            // Toggle
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(theme.primaryColor)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

// MARK: - Change Email View
struct ChangeEmailView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var theme: ThemeManager
    @State private var newEmail = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 25) {
                    Text("Changer l'email")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                        .padding(.top, 30)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Nouvel email")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                        
                        TextField("Entrez votre nouvel email", text: $newEmail)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                            .foregroundColor(theme.textPrimary)
                            .padding()
                            .background(theme.surfaceColor)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(theme.borderColor, lineWidth: 1)
                            )
                    }
                    .padding(.horizontal, 20)
                    
                    Button {
                        // Action pour changer l'email
                        alertMessage = "Fonctionnalité à implémenter"
                        showAlert = true
                    } label: {
                        Text("Enregistrer")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(theme.accentGradient)
                            .cornerRadius(12)
                            .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                    .foregroundColor(theme.textPrimary)
                }
            }
            .alert("Information", isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
}

// MARK: - Change Password View
struct ChangePasswordView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var theme: ThemeManager
    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 25) {
                        Text("Changer le mot de passe")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                            .padding(.top, 30)
                        
                        VStack(spacing: 20) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Mot de passe actuel")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                
                                SecureField("Entrez votre mot de passe actuel", text: $currentPassword)
                                    .foregroundColor(theme.textPrimary)
                                    .padding()
                                    .background(theme.surfaceColor)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(theme.borderColor, lineWidth: 1)
                                    )
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Nouveau mot de passe")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                
                                SecureField("Entrez votre nouveau mot de passe", text: $newPassword)
                                    .foregroundColor(theme.textPrimary)
                                    .padding()
                                    .background(theme.surfaceColor)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(theme.borderColor, lineWidth: 1)
                                    )
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Confirmer le mot de passe")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                
                                SecureField("Confirmez votre nouveau mot de passe", text: $confirmPassword)
                                    .foregroundColor(theme.textPrimary)
                                    .padding()
                                    .background(theme.surfaceColor)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(theme.borderColor, lineWidth: 1)
                                    )
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        Button {
                            // Validation
                            guard !currentPassword.isEmpty else {
                                alertMessage = "Veuillez entrer votre mot de passe actuel"
                                showAlert = true
                                return
                            }
                            
                            guard !newPassword.isEmpty else {
                                alertMessage = "Veuillez entrer un nouveau mot de passe"
                                showAlert = true
                                return
                            }
                            
                            guard newPassword == confirmPassword else {
                                alertMessage = "Les mots de passe ne correspondent pas"
                                showAlert = true
                                return
                            }
                            
                            guard newPassword.count >= 6 else {
                                alertMessage = "Le mot de passe doit contenir au moins 6 caractères"
                                showAlert = true
                                return
                            }
                            
                            // Action pour changer le mot de passe
                            alertMessage = "Fonctionnalité à implémenter"
                            showAlert = true
                        } label: {
                            Text("Enregistrer")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(theme.accentGradient)
                                .cornerRadius(12)
                                .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                    .foregroundColor(theme.textPrimary)
                }
            }
            .alert("Information", isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
}

