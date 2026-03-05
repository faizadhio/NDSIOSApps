//
//  FilterViewModel.swift
//  NDSSimple
//

import Foundation
import Combine

@MainActor
final class FilterViewModel: ObservableObject {

    @Published var attributes: [FilterItem] = []
    @Published var levels: [FilterItem] = []
    @Published var types: [FilterItem] = []
    @Published var fields: [FilterItem] = []
    @Published var isLoading: Bool = false

    private let service: DigimonServiceProtocol

    init(service: DigimonServiceProtocol = DigimonService.shared) {
        self.service = service
        Task { await fetchAll() }
    }

    private func fetchAll() async {
        isLoading = true
        async let attrs = fetchSafe { try await self.service.fetchAttributes() }
        async let lvls = fetchSafe { try await self.service.fetchLevels() }
        async let typs = fetchSafe { try await self.service.fetchTypes() }
        async let flds = fetchSafe { try await self.service.fetchFields() }

        let results = await (attrs, lvls, typs, flds)
        attributes = results.0
        levels = results.1
        types = results.2
        fields = results.3
        isLoading = false
    }

    private func fetchSafe<T>(_ block: @escaping () async throws -> T) async -> T where T: ExpressibleByArrayLiteral {
        do {
            return try await block()
        } catch {
            return []
        }
    }
}
