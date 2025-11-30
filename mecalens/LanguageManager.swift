//
//  LanguageManager.swift
//  mecaLens1
//
//  Language Management for the app
//

import SwiftUI

class LanguageManager: ObservableObject {
    @AppStorage("selectedLanguage") var selectedLanguage: String = "Français"
    
    static let shared = LanguageManager()
    
    private init() {}
    
    var currentLanguage: AppLanguage {
        switch selectedLanguage {
        case "English":
            return .english
        case "العربية":
            return .arabic
        default:
            return .french
        }
    }
    
    func setLanguage(_ language: AppLanguage) {
        switch language {
        case .french:
            selectedLanguage = "Français"
        case .english:
            selectedLanguage = "English"
        case .arabic:
            selectedLanguage = "العربية"
        }
    }
    
    // MARK: - Localized Strings
    func localized(_ key: String) -> String {
        switch currentLanguage {
        case .french:
            return frenchStrings[key] ?? key
        case .english:
            return englishStrings[key] ?? key
        case .arabic:
            return arabicStrings[key] ?? key
        }
    }
    
    private let frenchStrings: [String: String] = [
        "settings": "Paramètres",
        "profile": "Profil",
        "favorites": "Favoris",
        "history": "Historique",
        "statistics": "Statistiques",
        "help": "Aide",
        "about": "À propos",
        "language": "Langue",
        "dark_mode": "Mode sombre",
        "logout": "Déconnexion",
        "change_photo": "Changer la photo",
        "full_name": "Nom complet",
        "email": "Email",
        "no_items": "Aucun élément",
        "no_favorites": "Aucun favori",
        "no_history": "Aucun historique",
        "save": "Enregistrer",
        "cancel": "Annuler",
        "select_language": "Sélectionner la langue"
    ]
    
    private let englishStrings: [String: String] = [
        "settings": "Settings",
        "profile": "Profile",
        "favorites": "Favorites",
        "history": "History",
        "statistics": "Statistics",
        "help": "Help",
        "about": "About",
        "language": "Language",
        "dark_mode": "Dark Mode",
        "logout": "Logout",
        "change_photo": "Change Photo",
        "full_name": "Full Name",
        "email": "Email",
        "no_items": "No items",
        "no_favorites": "No favorites",
        "no_history": "No history",
        "save": "Save",
        "cancel": "Cancel",
        "select_language": "Select Language"
    ]
    
    private let arabicStrings: [String: String] = [
        "settings": "الإعدادات",
        "profile": "الملف الشخصي",
        "favorites": "المفضلة",
        "history": "السجل",
        "statistics": "الإحصائيات",
        "help": "المساعدة",
        "about": "حول",
        "language": "اللغة",
        "dark_mode": "الوضع الداكن",
        "logout": "تسجيل الخروج",
        "change_photo": "تغيير الصورة",
        "full_name": "الاسم الكامل",
        "email": "البريد الإلكتروني",
        "no_items": "لا توجد عناصر",
        "no_favorites": "لا توجد مفضلات",
        "no_history": "لا يوجد سجل",
        "save": "حفظ",
        "cancel": "إلغاء",
        "select_language": "اختر اللغة"
    ]
}

enum AppLanguage: String, CaseIterable {
    case french = "Français"
    case english = "English"
    case arabic = "العربية"
    
    var flag: String {
        switch self {
        case .french: return "🇫🇷"
        case .english: return "🇬🇧"
        case .arabic: return "🇸🇦"
        }
    }
}

