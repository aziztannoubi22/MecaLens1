//
//  NewService.swift
//  mecaLens1
//
//  Created by mac01L04 on 24/11/2025.
//

import Foundation

struct NewsArticle: Identifiable {
    let id = UUID()
    let title: String
    let description: String?
    let url: String
    let urlToImage: String?
    let sourceName: String?
    let publishedAt: Date?
}

@MainActor
final class NewsService: NSObject, ObservableObject {
    @Published var articles: [NewsArticle] = []
    
    private var currentElement = ""
    private var currentTitle = ""
    private var currentDescription = ""
    private var currentLink = ""
    private var currentDate = ""
    private var currentImageURL: String?
    private var currentSource: String?
    private var limit = 6
    
    func fetchVehicleNews(pageSize: Int = 6) async {
        limit = pageSize
        
        // Ajouter un timestamp et un paramètre aléatoire pour forcer le refresh
        let timestamp = Int(Date().timeIntervalSince1970)
        let random = Int.random(in: 1000...9999)
        guard let url = URL(string: "https://news.google.com/rss/search?q=vehicule+automobile+transport&hl=fr&gl=FR&ceid=FR:fr&tbs=qdr:d&_=\(timestamp)\(random)") else {
            return
        }
        
        do {
            var request = URLRequest(url: url)
            request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
            request.timeoutInterval = 15
            request.setValue("no-cache", forHTTPHeaderField: "Cache-Control")
            request.setValue("no-cache", forHTTPHeaderField: "Pragma")
            
            // Vider les articles avant de charger de nouveaux
            await MainActor.run {
                articles.removeAll()
            }
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            // Vérifier que la réponse est valide
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                await MainActor.run {
                    parseGoogleFeed(data: data)
                }
            } else {
                print("NewsService: Invalid response")
            }
        } catch {
            print("NewsService error:", error)
        }
    }
    
    private func parseGoogleFeed(data: Data) {
        // Vider d'abord pour forcer la mise à jour de la vue
        articles.removeAll()
        currentElement = ""
        currentTitle = ""
        currentDescription = ""
        currentLink = ""
        currentDate = ""
        currentImageURL = nil
        currentSource = nil
        
        let parser = XMLParser(data: data)
        parser.delegate = self
        parser.shouldResolveExternalEntities = false
        parser.parse()
        
        // Forcer la mise à jour de la vue après le parsing
        objectWillChange.send()
    }
}

extension NewsService: XMLParserDelegate {
    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String] = [:]) {
        currentElement = elementName
        
        if elementName == "item" {
            currentTitle = ""
            currentDescription = ""
            currentLink = ""
            currentDate = ""
            currentImageURL = nil
            currentSource = nil
        }
        
        if elementName.lowercased().contains("media:content"),
           let url = attributeDict["url"] {
            currentImageURL = url
        }
        
        if elementName.lowercased().contains("source") {
            currentSource = ""
        }
    }
    
    func parser(_ parser: XMLParser, foundCharacters string: String) {
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        switch currentElement {
        case "title":
            currentTitle += trimmed + " "
        case "description":
            currentDescription += trimmed + " "
        case "link":
            currentLink += trimmed
        case "pubDate":
            currentDate += trimmed
        case let name where name.lowercased().contains("source"):
            currentSource? += trimmed
        default:
            break
        }
    }
    
    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        if elementName == "item" {
            guard !currentTitle.isEmpty, !currentLink.isEmpty else { return }
            
            let cleanDescription = sanitize(description: currentDescription)
            let imageURL = currentImageURL ?? extractFirstImageURL(from: currentDescription)
            let article = NewsArticle(
                title: currentTitle.trimmingCharacters(in: .whitespacesAndNewlines),
                description: cleanDescription,
                url: currentLink.trimmingCharacters(in: .whitespacesAndNewlines),
                urlToImage: imageURL,
                sourceName: currentSource?.trimmingCharacters(in: .whitespacesAndNewlines),
                publishedAt: parseDate(currentDate)
            )
            articles.append(article)
            
            if articles.count >= limit {
                parser.abortParsing()
            }
        }
    }
    
    private func sanitize(description: String) -> String? {
        guard !description.isEmpty else { return nil }
        let data = Data(description.utf8)
        guard let attributed = try? NSAttributedString(
            data: data,
            options: [
                .documentType: NSAttributedString.DocumentType.html,
                .characterEncoding: String.Encoding.utf8.rawValue
            ],
            documentAttributes: nil
        ) else {
            return description
        }
        let trimmed = attributed.string.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
    
    private func extractFirstImageURL(from html: String) -> String? {
        guard let range = html.range(of: "src=\"") else { return nil }
        let substring = html[range.upperBound...]
        guard let endRange = substring.firstIndex(of: "\"") else { return nil }
        return String(substring[..<endRange])
    }
    
    private func parseDate(_ value: String) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "E, d MMM yyyy HH:mm:ss Z"
        return formatter.date(from: value)
    }
}

