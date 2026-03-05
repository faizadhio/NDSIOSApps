//
//  FilterChipView.swift
//  NDSSimple
//

import SwiftUI

struct FilterChipView: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .foregroundColor(isSelected ? .white : .orange)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.orange : Color.orange.opacity(0.12))
                )
                .overlay(
                    Capsule()
                        .stroke(Color.orange.opacity(0.4), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}
