//
//  FilterModels.swift
//  NDSSimple
//

import Foundation

struct FilterItem: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let href: String?

    init(id: Int, name: String, href: String? = nil) {
        self.id = id
        self.name = name
        self.href = href
    }
}

struct FilterContent: Decodable {
    let name: String
    let description: String?
    let fields: [FilterItem]
}

struct FilterListResponse: Decodable {
    let content: FilterContent
    let pageable: Pageable
}
