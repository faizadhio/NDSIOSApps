//
//  DigimonCardView.swift
//  NDSSimple
//

import SwiftUI

struct DigimonCardView: View {
    let item: DigimonListItem

    private var cardGradient: LinearGradient {
        let palettes: [[Color]] = [
            [Color(red: 0.18, green: 0.10, blue: 0.38), Color(red: 0.55, green: 0.20, blue: 0.70)],
            [Color(red: 0.10, green: 0.22, blue: 0.44), Color(red: 0.20, green: 0.55, blue: 0.85)],
            [Color(red: 0.38, green: 0.10, blue: 0.10), Color(red: 0.85, green: 0.35, blue: 0.20)],
            [Color(red: 0.10, green: 0.30, blue: 0.22), Color(red: 0.20, green: 0.70, blue: 0.50)],
            [Color(red: 0.30, green: 0.25, blue: 0.10), Color(red: 0.85, green: 0.65, blue: 0.20)],
        ]
        let palette = palettes[item.id % palettes.count]
        return LinearGradient(colors: palette, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 20)
                .fill(cardGradient)
                .shadow(color: .black.opacity(0.35), radius: 8, x: 0, y: 4)

            if let url = URL(string: item.image) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .padding(.top, 16)
                            .padding(.horizontal, 8)
                    case .failure:
                        Image(systemName: "photo")
                            .font(.system(size: 40))
                            .foregroundColor(.white.opacity(0.3))
                            .frame(maxHeight: .infinity)
                    case .empty:
                        ProgressView()
                            .tint(.white)
                            .frame(maxHeight: .infinity)
                    @unknown default:
                        EmptyView()
                    }
                }
            } else {
                Image(systemName: "questionmark.circle")
                    .font(.system(size: 44))
                    .foregroundColor(.white.opacity(0.3))
                    .frame(maxHeight: .infinity)
            }

            // Name overlay
            VStack(spacing: 2) {
                Text(item.name)
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .shadow(color: .black.opacity(0.6), radius: 4)

                Text("No. \(item.id)")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.6))
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(
                    colors: [.clear, .black.opacity(0.65)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .clipShape(
                    .rect(bottomLeadingRadius: 20, bottomTrailingRadius: 20)
                )
            )
        }
        .frame(height: 180)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}
