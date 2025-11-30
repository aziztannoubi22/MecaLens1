//
//  ImageLoader.swift
//  MecaLens
//

import SwiftUI

final class ImageLoader {
    static let shared = ImageLoader()
    let cache = NSCache<NSString, UIImage>()

    private init() {}

    func image(from url: URL) -> UIImage? {
        // Essayer avec le chemin absolu
        if let cached = cache.object(forKey: url.path as NSString) {
            return cached
        }
        
        // Essayer avec l'URL absolue
        if let cached = cache.object(forKey: url.absoluteString as NSString) {
            return cached
        }

        guard let data = try? Data(contentsOf: url),
              let image = UIImage(data: data) else {
            return nil
        }

        cache.setObject(image, forKey: url.path as NSString)
        cache.setObject(image, forKey: url.absoluteString as NSString)
        return image
    }
}

struct CarPartImageView: View {
    let resource: String
    let repository: CarPartRepository
    @State private var loadedImage: UIImage?

    var body: some View {
        Group {
            if resource.hasPrefix("http"), let url = URL(string: resource) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        placeholder
                    case .empty:
                        ProgressView()
                    @unknown default:
                        placeholder
                    }
                }
            } else if let image = loadedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                placeholder
                    .onAppear {
                        loadImage()
                    }
            }
        }
    }
    
    private func loadImage() {
        Task {
            if let url = repository.imageURL(for: resource) {
                if let image = ImageLoader.shared.image(from: url) {
                    await MainActor.run {
                        loadedImage = image
                    }
                } else {
                    // Charger depuis le disque
                    if let data = try? Data(contentsOf: url),
                       let image = UIImage(data: data) {
                        ImageLoader.shared.cache.setObject(image, forKey: url.path as NSString)
                        await MainActor.run {
                            loadedImage = image
                        }
                    }
                }
            } else if let image = UIImage(named: resource) {
                await MainActor.run {
                    loadedImage = image
                }
            }
        }
    }

    private var placeholder: some View {
        ZStack {
            Color.secondary.opacity(0.1)
            Image(systemName: "photo")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
        }
    }
}

