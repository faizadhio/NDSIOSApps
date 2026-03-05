//
//  DigimonListView.swift
//  NDSSimple
//

import SwiftUI

struct DigimonListView: View {

    @StateObject private var viewModel = DigimonListViewModel()
    @StateObject private var filterVM = FilterViewModel()

    @State private var showAttributePicker = false
    @State private var showLevelPicker = false

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemBackground)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    searchHeader
                    filterBar
                    Divider()

                    if let error = viewModel.error, viewModel.digimons.isEmpty {
                        ErrorView(error: error, onRetry: { viewModel.reset() })
                    } else {
                        digimonGrid
                    }
                }
            }
            .navigationBarHidden(true)
            .confirmationDialog("Filter by Attribute", isPresented: $showAttributePicker, titleVisibility: .visible) {
                Button("Any Attribute") { viewModel.selectedAttribute = nil }
                ForEach(filterVM.attributes) { item in
                    Button(item.name) { viewModel.selectedAttribute = item.name }
                }
                Button("Cancel", role: .cancel) {}
            }
            .confirmationDialog("Filter by Level", isPresented: $showLevelPicker, titleVisibility: .visible) {
                Button("Any Level") { viewModel.selectedLevel = nil }
                ForEach(filterVM.levels) { item in
                    Button(item.name) { viewModel.selectedLevel = item.name }
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private var searchHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.orange)
                TextField("Search Digimon...", text: $viewModel.searchText)
                    .foregroundColor(.primary)
                    .autocorrectionDisabled()

                if !viewModel.searchText.isEmpty {
                    Button {
                        viewModel.searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(.systemGray6))
            )

            Text("Digimon")
                .font(.largeTitle.bold())
                .foregroundStyle(
                    LinearGradient(colors: [.orange, .yellow], startPoint: .leading, endPoint: .trailing)
                )
                .padding(.top, 4)
        }
        .padding(.horizontal, 16)
        .padding(.top, 56)
        .padding(.bottom, 12)
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {

                FilterChipView(
                    title: "All",
                    isSelected: viewModel.selectedAttribute == nil &&
                                viewModel.selectedLevel == nil
                ) {
                    viewModel.resetAllFilters()
                }

                FilterChipView(
                    title: viewModel.selectedAttribute ?? "Attribute ▾",
                    isSelected: viewModel.selectedAttribute != nil
                ) {
                    showAttributePicker = true
                }
                
                FilterChipView(
                    title: viewModel.selectedLevel ?? "Level ▾",
                    isSelected: viewModel.selectedLevel != nil
                ) {
                    showLevelPicker = true
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
    }

    private var digimonGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(viewModel.digimons) { item in
                    NavigationLink(destination: DigimonDetailView(id: item.id, name: item.name)) {
                        DigimonCardView(item: item)
                    }
                    .buttonStyle(.plain)
                    .onAppear {
                        if item.id == viewModel.digimons.last?.id {
                            Task { await viewModel.loadMore() }
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)

            if viewModel.isLoading {
                HStack(spacing: 10) {
                    ProgressView().tint(.orange)
                    Text("Loading more…")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 20)
            } else if let error = viewModel.error, !viewModel.digimons.isEmpty {
                VStack(spacing: 8) {
                    Text(error.localizedDescription)
                        .font(.caption)
                        .foregroundColor(.orange)
                        .multilineTextAlignment(.center)
                    Button("Retry") { Task { await viewModel.loadMore() } }
                        .font(.caption.bold())
                        .foregroundColor(.orange)
                }
                .padding(.vertical, 16)
            } else if !viewModel.hasMore && !viewModel.digimons.isEmpty {
                Text("All Digimon loaded 🎉")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.vertical, 16)
            }
        }
        .id(viewModel.resetToken)
        .scrollIndicators(.hidden)
    }
}
