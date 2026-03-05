//
//  DigimonListResponse.swift
//  NDSSimple
//

import Foundation

struct DigimonListResponse: Decodable {
    let content: [DigimonListItem]
    let pageable: Pageable
}

struct DigimonListItem: Decodable, Identifiable {
    let id: Int
    let name: String
    let href: String
    let image: String
}

struct Pageable: Decodable {
    let currentPage: Int
    let elementsOnPage: Int
    let totalElements: Int
    let totalPages: Int
    let previousPage: String?
    let nextPage: String?
}
