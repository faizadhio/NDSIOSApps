//
//  DigimonDetailViewModel.swift
//  NDSSimple
//

import Foundation
import Combine

@MainActor
final class DigimonDetailViewModel: ObservableObject {

    @Published var detail: DigimonDetail? = nil
    @Published var isLoading: Bool = false
    @Published var error: NetworkError? = nil

    private let service: DigimonServiceProtocol

    init(service: DigimonServiceProtocol = DigimonService.shared) {
        self.service = service
    }

    func load(id: Int) {
        guard !isLoading else { return }
        Task { await fetch(id: id) }
    }

    private func fetch(id: Int) async {
        isLoading = true
        error = nil
        do {
            detail = try await service.fetchDigimonDetail(id: id)
        } catch let err as NetworkError {
            error = err
        } catch {
            self.error = .unknown(error)
        }
        isLoading = false
    }
}
