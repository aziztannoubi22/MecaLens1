//
//  ChatbotVoiceAssistant.swift
//  mecaLens1
//

import SwiftUI
import AVFoundation
import Speech

struct ChatMessage: Identifiable {
    enum Role {
        case user, bot
    }
    
    let id = UUID()
    let role: Role
    let text: String
}

struct ChatbotView: View {
    @Binding var showChatbot: Bool
    @State private var messages: [ChatMessage] = [
        ChatMessage(role: .bot, text: "Bonjour ! Posez-moi une question ou appuyez sur le micro pour lancer l'assistant vocal.")
    ]
    @State private var inputText = ""
    @State private var isSending = false
    @State private var isRecording = false
    @FocusState private var isInputFocused: Bool
    
    @StateObject private var transcriber = VoiceTranscriber()
    @StateObject private var speaker = VoiceSpeaker()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 12) {
                            ForEach(messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .onChange(of: messages.count) { _ in
                        if let last = messages.last?.id {
                            withAnimation {
                                proxy.scrollTo(last, anchor: .bottom)
                            }
                        }
                    }
                }
                
                if isSending {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text("Assistant en cours d'écriture...")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                inputSection
            }
            .padding()
            .navigationTitle("Assistant vocal")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") {
                        showChatbot = false
                    }
                }
            }
        }
        .onReceive(transcriber.$transcript) { transcript in
            if isRecording {
                inputText = transcript
            }
        }
        .onDisappear {
            transcriber.stopTranscribing()
            speaker.stop()
        }
    }
    
    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                TextField("Dictez ou tapez votre question", text: $inputText, axis: .vertical)
                    .focused($isInputFocused)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3)
                
                Button {
                    toggleRecording()
                } label: {
                    Image(systemName: isRecording ? "waveform.circle.fill" : "mic.circle.fill")
                        .font(.system(size: 30))
                        .foregroundStyle(isRecording ? .red : .primary)
                        .accessibilityLabel(isRecording ? "Arrêter la dictée" : "Démarrer la dictée vocale")
                }
                
                Button {
                    Task { await sendMessage() }
                } label: {
                    Image(systemName: "paperplane.circle.fill")
                        .font(.system(size: 30))
                        .foregroundStyle(inputText.isEmpty ? .gray : .accentColor)
                        .accessibilityLabel("Envoyer")
                }
                .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSending)
            }
            
            Text("Le micro déclenche la reconnaissance vocale. L'assistant lit aussi les réponses.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    private func toggleRecording() {
        if isRecording {
            transcriber.stopTranscribing()
            isRecording = false
        } else {
            Task {
                do {
                    try await transcriber.startTranscribing()
                    isRecording = true
                } catch {
                    messages.append(ChatMessage(role: .bot, text: "Dictée indisponible : \(error.localizedDescription)"))
                    isRecording = false
                }
            }
        }
    }
    
    private func sendMessage() async {
        let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        messages.append(ChatMessage(role: .user, text: trimmed))
        inputText = ""
        isSending = true
        isRecording = false
        transcriber.stopTranscribing()
        
        do {
            let response = try await ChatbotService.shared.sendMessage(trimmed)
            messages.append(ChatMessage(role: .bot, text: response))
            speaker.speak(response)
        } catch {
            messages.append(ChatMessage(role: .bot, text: "Erreur: \(error.localizedDescription)"))
        }
        
        isSending = false
    }
}

private struct MessageBubble: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.role == .bot {
                bubble
                Spacer(minLength: 30)
            } else {
                Spacer(minLength: 30)
                bubble
            }
        }
    }
    
    private var bubble: some View {
        Text(message.text)
            .padding(12)
            .foregroundColor(message.role == .bot ? .primary : .white)
            .background(
                Group {
                    if message.role == .bot {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color(.systemGray6))
                    } else {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.accentColor)
                    }
                }
            )
    }
}

// MARK: - Chatbot service

@MainActor
class ChatbotService: ObservableObject {
    static let shared = ChatbotService()
    private init() {}
    
    private func getAPIKey() -> String? {
        Bundle.main.object(forInfoDictionaryKey: "GEMINI_API_KEY") as? String
    }
    
    private let model = "gemini-2.5-flash"
    private var apiURL: String {
        "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent"
    }
    
    func sendMessage(_ message: String) async throws -> String {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else {
            return generateFallbackResponse(for: message)
        }
        
        guard let url = URL(string: apiURL) else {
            throw ChatbotError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let payload: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": message]
                    ]
                ]
            ]
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: payload, options: [])
        
        #if DEBUG
        print("[Gemini] POST \(apiURL) body preview: \(message.prefix(200))")
        #endif
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        if let http = response as? HTTPURLResponse {
            guard (200...299).contains(http.statusCode) else {
                if let bodyString = String(data: data, encoding: .utf8) {
                    throw ChatbotError.apiErrorWithBody(statusCode: http.statusCode, body: bodyString)
                } else {
                    throw ChatbotError.apiError
                }
            }
        }
        
        do {
            let decoded = try JSONDecoder().decode(GeminiGenerateContentResponse.self, from: data)
            if let first = decoded.candidates.first,
               let part = first.content.parts.first,
               let text = part.text,
               !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return text.trimmingCharacters(in: .whitespacesAndNewlines)
            } else {
                #if DEBUG
                let raw = String(data: data, encoding: .utf8) ?? "<non-utf8>"
                print("[Gemini] réponse décodée mais pas de texte trouvé. Raw:\n\(raw)")
                #endif
                return generateFallbackResponse(for: message)
            }
        } catch {
            #if DEBUG
            let raw = String(data: data, encoding: .utf8) ?? "<non-utf8>"
            print("[Gemini] Erreur de décodage: \(error). Raw:\n\(raw)")
            #endif
            throw error
        }
    }
    
    private func generateFallbackResponse(for message: String) -> String {
        let lower = message.lowercased()
        if lower.contains("moteur") || lower.contains("engine") {
            return "Le moteur est le cœur de votre véhicule. Il convertit l'énergie du carburant en mouvement. Les problèmes courants incluent la surchauffe ou une perte de puissance."
        } else if lower.contains("frein") || lower.contains("brake") {
            return "Le système de freinage est crucial pour votre sécurité. Des bruits, une pédale molle ou une distance accrue requièrent un contrôle."
        } else if lower.contains("transmission") {
            return "La transmission transmet la puissance du moteur aux roues. Veillez aux retards de passage, vibrations ou fuites."
        } else if lower.contains("batterie") || lower.contains("battery") {
            return "La batterie alimente le démarrage et l'électronique. Contrôlez la tension et la corrosion des bornes."
        } else {
            return "Je suis là pour vous aider avec vos questions sur la mécanique automobile. Donnez-moi quelques détails supplémentaires."
        }
    }
}

// MARK: - Errors & Gemini response structs

enum ChatbotError: Error, LocalizedError {
    case invalidURL
    case apiError
    case invalidResponse
    case apiErrorWithBody(statusCode: Int, body: String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "URL invalide"
        case .apiError: return "Erreur API inconnue"
        case .invalidResponse: return "Réponse invalide"
        case .apiErrorWithBody(let code, let body): return "HTTP \(code): \(body)"
        }
    }
}

struct GeminiGenerateContentResponse: Codable {
    let candidates: [Candidate]
    
    struct Candidate: Codable {
        let content: Content
    }
    struct Content: Codable {
        let parts: [Part]
    }
    struct Part: Codable {
        let text: String?
    }
}

// MARK: - Speech helpers

final class VoiceTranscriber: NSObject, ObservableObject {
    @Published var transcript: String = ""
    
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "fr-FR"))
    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    
    func startTranscribing() async throws {
        guard recognizer?.isAvailable == true else {
            throw VoiceTranscriberError.recognizerUnavailable
        }
        
        let status = await requestAuthorization()
        guard status == .authorized else {
            throw VoiceTranscriberError.authorizationDenied
        }
        
        try configureAudioSession()
        
        transcript = ""
        request = SFSpeechAudioBufferRecognitionRequest()
        guard let request else { throw VoiceTranscriberError.recognizerUnavailable }
        request.shouldReportPartialResults = true
        
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            request.append(buffer)
        }
        
        audioEngine.prepare()
        try audioEngine.start()
        
        task = recognizer?.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }
            if let result = result {
                DispatchQueue.main.async {
                    self.transcript = result.bestTranscription.formattedString
                }
            }
            if error != nil {
                self.stopTranscribing()
            }
        }
    }
    
    func stopTranscribing() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        task?.cancel()
        task = nil
    }
    
    private func requestAuthorization() async -> SFSpeechRecognizerAuthorizationStatus {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }
    }
    
    private func configureAudioSession() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.record, mode: .measurement, options: .duckOthers)
        try session.setActive(true, options: .notifyOthersOnDeactivation)
    }
}

enum VoiceTranscriberError: LocalizedError {
    case authorizationDenied
    case recognizerUnavailable
    
    var errorDescription: String? {
        switch self {
        case .authorizationDenied:
            return "L'accès au micro est nécessaire pour la dictée."
        case .recognizerUnavailable:
            return "La reconnaissance vocale est indisponible pour le moment."
        }
    }
}

final class VoiceSpeaker: ObservableObject {
    private let synthesizer = AVSpeechSynthesizer()
    
    func speak(_ text: String, locale: String = "fr-FR") {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: locale)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.95
        synthesizer.speak(utterance)
    }
    
    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }
}


