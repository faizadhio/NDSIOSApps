//
//  DigimonListViewModel.swift
//  NDSSimple
//
//  NOTE: The digi-api /digimon list endpoint only supports server-side filtering
//  by `name`, `attribute`, and `level`. The `type` parameter is not supported
//  by the API so the Type filter chip has been removed from the UI.
//

import Foundation
import Combine

@MainActor
final class DigimonListViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published var digimons: [DigimonListItem] = []
    @Published var isLoading: Bool = false
    @Published var error: NetworkError? = nil
    @Published var hasMore: Bool = true
    @Published var resetToken: UUID = UUID()

    // MARK: - Filters (server-side supported by digi-api)

    @Published var searchText: String = "" {
        didSet { scheduleSearch() }
    }
    @Published var selectedAttribute: String? = nil {
        didSet { if !isResettingFilters { reset() } }
    }
    @Published var selectedLevel: String? = nil {
        didSet { if !isResettingFilters { reset() } }
    }

    // MARK: - Private

    private let pageSize: Int = 8
    private var currentPage: Int = 0
    private var isResettingFilters: Bool = false  // prevents double reset when clearing multiple filters
    private var searchTask: Task<Void, Never>? = nil
    private var loadTask: Task<Void, Never>? = nil
    private let service: DigimonServiceProtocol

    // MARK: - Init

    init(service: DigimonServiceProtocol = DigimonService.shared) {
        self.service = service
        Task { await loadMore() }
    }

    // MARK: - Search Debounce

    private func scheduleSearch() {
        searchTask?.cancel()
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            guard !Task.isCancelled else { return }
            reset()
        }
    }

    // MARK: - Load More (Infinite Scroll)

    func loadMore() async {
        guard !isLoading && hasMore else { return }

        isLoading = true
        error = nil

        do {
            let response = try await service.fetchDigimonList(
                page: currentPage,
                pageSize: pageSize,
                name: searchText.isEmpty ? nil : searchText,
                attribute: selectedAttribute,
                level: selectedLevel
            )
            guard !Task.isCancelled else { return }
            digimons.append(contentsOf: response.content)
            currentPage += 1
            hasMore = currentPage < response.pageable.totalPages
        } catch let err as NetworkError {
            if !Task.isCancelled { error = err }
        } catch {
            if !Task.isCancelled { self.error = .unknown(error) }
        }

        if !Task.isCancelled { isLoading = false }
    }

    // MARK: - Reset & Reload

    /// Clears ALL filters at once then resets — avoids double-reset from
    /// each @Published didSet observer firing separately.
    func resetAllFilters() {
        isResettingFilters = true
        selectedAttribute = nil
        selectedLevel = nil
        isResettingFilters = false
        reset()
    }

    func reset() {
        loadTask?.cancel()
        searchTask?.cancel()

        digimons = []
        isLoading = false
        error = nil
        currentPage = 0
        hasMore = true
        resetToken = UUID()

        loadTask = Task { await loadMore() }
    }
}
