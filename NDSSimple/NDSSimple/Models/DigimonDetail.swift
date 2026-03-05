//
//  DigimonDetail.swift
//  NDSSimple
//

import Foundation

struct DigimonDetail: Decodable, Identifiable {
    let id: Int
    let name: String
    let xAntibody: Bool
    let images: [DigimonDetailImage]
    let levels: [DigimonLevel]
    let types: [DigimonType]
    let attributes: [DigimonAttribute]
    let fields: [DigimonField]
    let releaseDate: String?
    let descriptions: [DigimonDescription]
    let skills: [DigimonSkill]

    var primaryImage: String? {
        images.first?.href
    }

    var allImages: [String] {
        images.map { $0.href }
    }
}

struct DigimonDetailImage: Decodable {
    let href: String
    let transparent: Bool
}

struct DigimonLevel: Decodable {
    let id: Int
    let level: String
}

struct DigimonType: Decodable {
    let id: Int
    let type: String
}

struct DigimonAttribute: Decodable {
    let id: Int
    let attribute: String
}

struct DigimonField: Decodable {
    let id: Int
    let field: String
    let image: String?
}

struct DigimonDescription: Decodable {
    let origin: String
    let language: String
    let description: String
}

struct DigimonSkill: Decodable {
    let id: Int
    let skill: String
    let translation: String?
    let description: String
}
