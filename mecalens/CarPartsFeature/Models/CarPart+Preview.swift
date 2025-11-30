//
//  CarPart+Preview.swift
//  MecaLens
//

import Foundation

extension CarPart {
    static let sample = CarPart(
        id: "alternator-pro",
        name: "Alternateur Performance 180A",
        category: "Système électrique",
        shortDescription: "Alternateur compact haute efficacité pour berlines et SUV.",
        longDescription: "Bobinages en cuivre haute densité, pont de diodes renforcé et roulements céramique réduisant 30% des pertes par frottement. Conforme ISO 9001 avec régulation intelligente de tension 12-15V pour gérer les pics d’accessoires modernes.",
        tags: ["électrique", "charging", "OEM"],
        images: ["Alternator/alternator-01.jpg"],
        lastUpdated: ISO8601DateFormatter().date(from: "2025-10-01T10:00:00Z")
    )

    static let samples: [CarPart] = [
        .sample,
        CarPart(
            id: "cooling-radiator",
            name: "Radiateur Aluminium 2 rangées",
            category: "Refroidissement",
            shortDescription: "Coeur brasé aluminium traitée anti-corrosion.",
            longDescription: "Tubes à ailettes micro-canales augmentant la surface d’échange de 18% et compatibles avec les liquides OAT/HOAT. Se monte plug-and-play sur plateformes PSA EMP2.",
            tags: ["refroidissement", "OEM"],
            images: ["radiateur/rad1.jpg"],
            lastUpdated: ISO8601DateFormatter().date(from: "2025-09-25T10:00:00Z")
        )
    ]
}

