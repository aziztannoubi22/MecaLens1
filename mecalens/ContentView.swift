import SwiftUI

// MARK: - Splash Screen View
struct SplashScreenView: View {
    @EnvironmentObject var theme: ThemeManager
    @State private var isActive = false
    @State private var size = 0.8
    @State private var opacity = 0.5
    
    var body: some View {
        if isActive {
            ContentView()
                .environmentObject(theme)
        } else {
            ZStack {
                // Background gradient
                theme.primaryGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Spacer()
                    
                    // Logo animé
                    Image("Logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 220, height: 220)
                        .scaleEffect(size)
                        .opacity(opacity)
                        .shadow(color: theme.shadowColor, radius: 25, x: 0, y: 12)
                    
                    // Nom de l'app
                    Text("MecaLens")
                        .font(.system(size: 42, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                        .opacity(opacity)
                        .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 3)
                    
                    Spacer()
                }
                .onAppear {
                    withAnimation(.easeIn(duration: 1.2)) {
                        self.size = 1.0
                        self.opacity = 1.0
                    }
                }
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    withAnimation {
                        self.isActive = true
                    }
                }
            }
        }
    }
}


// MARK: - Content View (Login Screen)
struct ContentView: View {
    @EnvironmentObject var theme: ThemeManager
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var showForgotPassword = false
    @State private var showSignUp = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var isLoggedIn = false
    @FocusState private var focusedField: Field?
    @StateObject private var userManager = UserManager.shared
    @StateObject private var notifStore = NotificationsStore()
    
    enum Field {
        case email, password
    }
    
    var body: some View {
        Group {
            if isLoggedIn {
                DashboardView()
                    .environmentObject(theme)
                    .environmentObject(notifStore)
            } else {
                loginView
            }
        }
    }
    
    private var loginView: some View {
        NavigationView {
            ZStack {
                // Background gradient
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 0) {
                        Spacer(minLength: 60)
                        
                        // Logo/App Name
                        VStack(spacing: 15) {
                            Image("Logo")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 120, height: 120)
                                .shadow(color: theme.shadowColor, radius: 15, x: 0, y: 8)
                            
                            Text("MecaLens")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundColor(theme.textPrimary)
                                .shadow(color: theme.shadowColor, radius: 3, x: 0, y: 2)
                        }
                        .padding(.bottom, 50)
                        
                        // Login Form
                        VStack(spacing: 20) {
                            // Email Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Email")
                                    .foregroundColor(theme.textPrimary)
                                    .fontWeight(.semibold)
                                
                                HStack(spacing: 12) {
                                    Image(systemName: "envelope.fill")
                                        .foregroundColor(theme.textSecondary)
                                        .frame(width: 20)
                                    
                                    TextField("Entrez votre email", text: $email)
                                        .focused($focusedField, equals: .email)
                                        .keyboardType(.emailAddress)
                                        .textInputAutocapitalization(.never)
                                        .autocorrectionDisabled(true)
                                        .submitLabel(.next)
                                        .foregroundColor(theme.textPrimary)
                                        .onSubmit {
                                            focusedField = .password
                                        }
                                }
                                .padding()
                                .background(theme.surfaceColor)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(theme.borderColor, lineWidth: 1)
                                )
                                .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 2)
                            }
                            
                            // Password Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Mot de passe")
                                    .foregroundColor(theme.textPrimary)
                                    .fontWeight(.semibold)
                                
                                HStack(spacing: 12) {
                                    Image(systemName: "lock.fill")
                                        .foregroundColor(theme.textSecondary)
                                        .frame(width: 20)
                                    
                                    if showPassword {
                                        TextField("Entrez votre mot de passe", text: $password)
                                            .focused($focusedField, equals: .password)
                                            .autocorrectionDisabled(true)
                                            .textInputAutocapitalization(.never)
                                            .submitLabel(.done)
                                            .foregroundColor(theme.textPrimary)
                                            .onSubmit {
                                                Task {
                                                    await loginAction()
                                                }
                                            }
                                    } else {
                                        SecureField("Entrez votre mot de passe", text: $password)
                                            .focused($focusedField, equals: .password)
                                            .foregroundColor(theme.textPrimary)
                                            .submitLabel(.done)
                                            .onSubmit {
                                                Task {
                                                    await loginAction()
                                                }
                                            }
                                    }
                                    
                                    Button {
                                        showPassword.toggle()
                                    } label: {
                                        Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                            .foregroundColor(theme.textSecondary)
                                    }
                                }
                                .padding()
                                .background(theme.surfaceColor)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(theme.borderColor, lineWidth: 1)
                                )
                                .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 2)
                            }
                            
                            // Forgot Password Button
                            HStack {
                                Spacer()
                                Button {
                                    showForgotPassword = true
                                } label: {
                                    Text("Mot de passe oublié?")
                                        .font(.subheadline)
                                        .foregroundColor(theme.primaryColor)
                                        .underline()
                                }
                            }
                            .padding(.top, -10)
                            
                            // Login Button
                            Button {
                                focusedField = nil
                                Task {
                                    await loginAction()
                                }
                            } label: {
                                HStack {
                                    if userManager.isLoading {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    }
                                    Text(userManager.isLoading ? "Connexion..." : "Se connecter")
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(theme.accentGradient)
                                .cornerRadius(12)
                                .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                            }
                            .disabled(userManager.isLoading)
                            .opacity(userManager.isLoading ? 0.6 : 1.0)
                            .padding(.top, 20)
                            
                            // Sign Up Section
                            HStack {
                                Text("Pas de compte?")
                                    .foregroundColor(theme.textPrimary)
                                
                                Button {
                                    showSignUp = true
                                } label: {
                                    Text("S'inscrire")
                                        .fontWeight(.bold)
                                        .foregroundColor(theme.primaryColor)
                                        .underline()
                                }
                            }
                            .padding(.top, 10)
                        }
                        .padding(.horizontal, 30)
                        
                        Spacer(minLength: 60)
                    }
                }
            }
            .onTapGesture {
                focusedField = nil
            }
            .sheet(isPresented: $showForgotPassword) {
                ForgotPasswordView()
                    .environmentObject(theme)
            }
            .sheet(isPresented: $showSignUp) {
                SignUpView()
                    .environmentObject(theme)
            }
            .alert("Connexion", isPresented: $showAlert) {
                Button("OK", role: .cancel) {
                    // Si connexion réussie, la navigation se fera automatiquement via isLoggedIn
                }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func loginAction() async {
        guard !email.isEmpty else {
            await MainActor.run {
                alertMessage = "Veuillez entrer votre email"
                showAlert = true
            }
            return
        }
        
        guard !password.isEmpty else {
            await MainActor.run {
                alertMessage = "Veuillez entrer votre mot de passe"
                showAlert = true
            }
            return
        }
        
        // Validation avec le backend
        do {
            let success = await userManager.authenticate(email: email, password: password)
            
            await MainActor.run {
                if success {
                    isLoggedIn = true
                    if let userName = userManager.userFullName ?? userManager.currentUser?.email {
                        alertMessage = "✅ Connexion réussie! Bienvenue \(userName)"
                    } else {
                        alertMessage = "✅ Connexion réussie! Bienvenue \(email)"
                    }
                    showAlert = true
                } else {
                    alertMessage = userManager.errorMessage ?? "❌ Email ou mot de passe incorrect"
                    showAlert = true
                }
            }
        } catch {
            await MainActor.run {
                alertMessage = "❌ Erreur: \(error.localizedDescription)"
                showAlert = true
            }
        }
    }

}



