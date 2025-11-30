//
//  CarPart.swift
//  MecaLens
//
//  Created for the Car Parts Library feature.
//

import Foundation

struct CarPart: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let category: String
    let shortDescription: String
    let longDescription: String
    let tags: [String]
    let images: [String]
    let lastUpdated: Date?

    enum CodingKeys: String, CodingKey {
        case id, name, category, shortDescription, longDescription, tags, images, lastUpdated
    }

    var primaryImage: String? {
        images.first
    }

    var isNew: Bool {
        guard let lastUpdated else { return false }
        return Calendar.current.dateComponents([.day], from: lastUpdated, to: Date()).day ?? 31 < 21
    }
}

extension Array where Element == CarPart {
    func indexed(by id: String) -> CarPart? {
        first { $0.id == id }
    }
}

