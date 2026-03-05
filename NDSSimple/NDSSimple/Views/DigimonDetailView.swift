//
//  DigimonDetailView.swift
//  NDSSimple
//

import SwiftUI

struct DigimonDetailView: View {
    let id: Int
    let name: String

    @StateObject private var viewModel = DigimonDetailViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var selectedImageIndex: Int = 0

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()

            if viewModel.isLoading {
                VStack(spacing: 16) {
                    ProgressView()
                        .tint(.orange)
                        .scaleEffect(1.4)
                    Text("Loading \(name)…")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            } else if let error = viewModel.error {
                ErrorView(error: error) { viewModel.load(id: id) }

            } else if let detail = viewModel.detail {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {

                        imageCarousel(images: detail.allImages)

                        VStack(alignment: .leading, spacing: 20) {
                            HStack(alignment: .top) {
                                Text(detail.name)
                                    .font(.title.bold())
                                    .foregroundColor(.primary)
                                if detail.xAntibody {
                                    Text("X-Antibody")
                                        .font(.caption.bold())
                                        .foregroundColor(.black)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Capsule().fill(Color.yellow))
                                }
                                Spacer()
                                Text("No. \(detail.id)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            // Release date
                            if let date = detail.releaseDate, !date.isEmpty {
                                Label(date, systemImage: "calendar")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            // Attributes
                            if !detail.attributes.isEmpty {
                                infoSection(title: "Attributes",
                                            items: detail.attributes.map { $0.attribute },
                                            color: .purple)
                            }

                            // Levels
                            if !detail.levels.isEmpty {
                                infoSection(title: "Level",
                                            items: detail.levels.map { $0.level },
                                            color: .blue)
                            }

                            // Types
                            if !detail.types.isEmpty {
                                infoSection(title: "Types",
                                            items: detail.types.map { $0.type },
                                            color: .teal)
                            }

                            // Fields
                            if !detail.fields.isEmpty {
                                infoSection(title: "Fields",
                                            items: detail.fields.map { $0.field },
                                            color: .orange)
                            }

                            // Description
                            if let englishDesc = detail.descriptions.first(where: {
                                $0.language.lowercased().contains("en")
                            }) {
                                VStack(alignment: .leading, spacing: 8) {
                                    sectionTitle("Description")
                                    Text(englishDesc.description)
                                        .font(.subheadline)
                                        .foregroundColor(.primary.opacity(0.8))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }

                            // Skills
                            if !detail.skills.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    sectionTitle("Skills")
                                    ForEach(detail.skills, id: \.id) { skill in
                                        skillCard(skill: skill)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 24)
                        .padding(.bottom, 40)
                    }
                }
                .scrollIndicators(.hidden)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .foregroundColor(.orange)
                }
            }
            ToolbarItem(placement: .principal) {
                Text(name)
                    .font(.headline)
                    .foregroundColor(.primary)
            }
        }
        .onAppear { viewModel.load(id: id) }
    }

    @ViewBuilder
    private func imageCarousel(images: [String]) -> some View {
        if images.isEmpty {
            Rectangle()
                .fill(Color(.systemGray6))
                .frame(height: 280)
        } else {
            ZStack(alignment: .bottom) {
                TabView(selection: $selectedImageIndex) {
                    ForEach(Array(images.enumerated()), id: \.offset) { idx, urlStr in
                        AsyncImage(url: URL(string: urlStr)) { phase in
                            switch phase {
                            case .success(let img):
                                img.resizable().scaledToFit()
                            case .empty:
                                ProgressView().tint(.orange)
                            default:
                                Image(systemName: "photo")
                                    .font(.system(size: 40))
                                    .foregroundColor(.secondary)
                            }
                        }
                        .tag(idx)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                if images.count > 1 {
                    HStack(spacing: 6) {
                        ForEach(0..<images.count, id: \.self) { idx in
                            Circle()
                                .fill(idx == selectedImageIndex
                                      ? Color.orange
                                      : Color.black.opacity(0.2))
                                .frame(width: idx == selectedImageIndex ? 8 : 5,
                                       height: idx == selectedImageIndex ? 8 : 5)
                        }
                    }
                    .padding(.bottom, 12)
                }
            }
            .frame(height: 300)
            .background(Color(.systemGray6))
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.headline)
            .foregroundStyle(
                LinearGradient(colors: [.orange, .yellow],
                               startPoint: .leading,
                               endPoint: .trailing)
            )
    }

    private func infoSection(title: String, items: [String], color: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle(title)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(items, id: \.self) { item in
                        Text(item)
                            .font(.caption.bold())
                            .foregroundColor(color)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(color.opacity(0.12)))
                            .overlay(Capsule().stroke(color.opacity(0.5), lineWidth: 1))
                    }
                }
                .padding(.horizontal, 1)
            }
        }
    }

    private func skillCard(skill: DigimonSkill) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "bolt.fill")
                    .foregroundColor(.orange)
                    .font(.caption)
                Text(skill.skill)
                    .font(.subheadline.bold())
                    .foregroundColor(.primary)
                if let translation = skill.translation, !translation.isEmpty {
                    Text("(\(translation))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            Text(skill.description)
                .font(.caption)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.systemGray6))
        )
    }
}
