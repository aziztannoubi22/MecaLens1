//
//  AuthService.swift
//  mecaLens1
//
//  Created by mac01L04 on 12/11/2025.
//

import Foundation
import SwiftUI

// MARK: - API Error
struct APIError: Error {
    let message: String
    let code: Int?
    
    init(_ message: String, code: Int? = nil) {
        self.message = message
        self.code = code
    }
}

// MARK: - Login Response Models
struct LoginResponse: Codable {
    let success: Bool
    let message: String
    let data: LoginData?
    
    struct LoginData: Codable {
        let user: UserData
        let token: String?
    }
    
    struct UserData: Codable {
        let id: String
        let email: String
        let fullName: String?
        
        enum CodingKeys: String, CodingKey {
            case id
            case email
            case fullName = "full_name"
        }
    }
}

// MARK: - Register Response Models
struct RegisterResponse: Codable {
    let success: Bool
    let message: String
    let data: RegisterData?
    
    struct RegisterData: Codable {
        let user: UserData
    }
    
    struct UserData: Codable {
        let id: String
        let email: String
        let fullName: String?
        
        enum CodingKeys: String, CodingKey {
            case id
            case email
            case fullName = "full_name"
        }
    }
}

// MARK: - Auth Service
class AuthService: ObservableObject {
    static let shared = AuthService()
    
    @Published var isAuthenticated = false
    @Published var currentUser: LoginResponse.UserData?
    
    private let baseURL = "https://api.example.com" // Remplacez par votre URL API
    private var authToken: String?
    
    private init() {
        // Charger l'état d'authentification depuis UserDefaults
        loadAuthState()
    }
    
    // MARK: - Authentication Methods
    
    func register(email: String, password: String, fullName: String) async throws {
        // TODO: Implémenter l'appel API réel
        // Pour l'instant, simulation d'une inscription réussie
        await MainActor.run {
            // Simuler une réponse d'inscription
            let userData = LoginResponse.UserData(
                id: UUID().uuidString,
                email: email,
                fullName: fullName.isEmpty ? nil : fullName
            )
            self.currentUser = userData
            self.isAuthenticated = true
        }
        
        // Simuler un délai réseau
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 secondes
    }
    
    func login(email: String, password: String) async throws {
        // TODO: Implémenter l'appel API réel
        // Pour l'instant, simulation d'une connexion réussie
        
        // Validation basique
        guard !email.isEmpty, !password.isEmpty else {
            throw APIError("L'email et le mot de passe sont requis")
        }
        
        // Simuler un délai réseau
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 secondes
        
        // Simuler une réponse de connexion
        await MainActor.run {
            let userData = LoginResponse.UserData(
                id: UUID().uuidString,
                email: email,
                fullName: "Utilisateur"
            )
            self.currentUser = userData
            self.isAuthenticated = true
            self.authToken = "mock_token_\(UUID().uuidString)"
            
            // Sauvegarder l'état d'authentification
            self.saveAuthState()
        }
    }
    
    func forgotPassword(email: String) async throws {
        // TODO: Implémenter l'appel API réel
        // Pour l'instant, simulation d'un envoi d'email
        
        guard !email.isEmpty else {
            throw APIError("L'email est requis")
        }
        
        // Simuler un délai réseau
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 secondes
        
        // Simuler une réponse
        print("✅ Email de réinitialisation envoyé à: \(email)")
    }
    
    func logout() {
        DispatchQueue.main.async {
            self.isAuthenticated = false
            self.currentUser = nil
            self.authToken = nil
            
            // Effacer l'état d'authentification
            self.clearAuthState()
        }
    }
    
    // MARK: - Private Methods
    
    private func saveAuthState() {
        UserDefaults.standard.set(isAuthenticated, forKey: "isAuthenticated")
        if let user = currentUser {
            let encoder = JSONEncoder()
            if let data = try? encoder.encode(user) {
                UserDefaults.standard.set(data, forKey: "currentUser")
            }
        }
        if let token = authToken {
            UserDefaults.standard.set(token, forKey: "authToken")
        }
    }
    
    private func loadAuthState() {
        isAuthenticated = UserDefaults.standard.bool(forKey: "isAuthenticated")
        if let data = UserDefaults.standard.data(forKey: "currentUser") {
            let decoder = JSONDecoder()
            if let user = try? decoder.decode(LoginResponse.UserData.self, from: data) {
                currentUser = user
            }
        }
        authToken = UserDefaults.standard.string(forKey: "authToken")
    }
    
    private func clearAuthState() {
        UserDefaults.standard.removeObject(forKey: "isAuthenticated")
        UserDefaults.standard.removeObject(forKey: "currentUser")
        UserDefaults.standard.removeObject(forKey: "authToken")
    }
}

