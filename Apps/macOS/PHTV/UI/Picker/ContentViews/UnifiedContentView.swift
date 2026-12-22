//
//  UnifiedContentView.swift
//  PHTV
//
//  Created by Phạm Hùng Tiến on 2026.
//  Copyright © 2026 Phạm Hùng Tiến. All rights reserved.
//

import SwiftUI

// MARK: - Unified Content View

struct UnifiedContentView: View {
    var onEmojiSelected: (String) -> Void
    var onClose: (() -> Void)?

    private let database = EmojiDatabase.shared

    @State private var searchText = ""
    @State private var emojiSearchResults: [EmojiItem] = []
    @FocusState private var isSearchFocused: Bool

    private let iconColumns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 7)

    var body: some View {
        VStack(spacing: 0) {
            // Search bar
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary.opacity(0.7))
                TextField(L("Tìm emoji..."), text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                    .focused($isSearchFocused)
                if !searchText.isEmpty {
                    Button(action: {
                        searchText = ""
                        emojiSearchResults = []
                        isSearchFocused = true
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary.opacity(0.7))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                PHTVRoundedRect(cornerRadius: 8)
                    .fill(Color(NSColor.controlBackgroundColor).opacity(0.5))
                    .overlay(
                        PHTVRoundedRect(cornerRadius: 8)
                            .strokeBorder(Color.accentColor.opacity(isSearchFocused ? 0.3 : 0), lineWidth: 1.5)
                    )
            )
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .animation(.easeInOut(duration: 0.2), value: isSearchFocused)

            Divider()

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Emojis Section
                if !searchText.isEmpty {
                    // Search results for emojis (cached)
                    if !emojiSearchResults.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Image(systemName: "face.smiling")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                                Text("Emojis")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.secondary)
                                    .textCase(.uppercase)
                            }
                            .padding(.horizontal, 4)

                            LazyVGrid(columns: iconColumns, spacing: 12) {
                                ForEach(emojiSearchResults.prefix(14), id: \.id) { emojiItem in
                                    Button(action: {
                                        onEmojiSelected(emojiItem.emoji)
                                    }) {
                                        Text(emojiItem.emoji)
                                            .font(.system(size: 30))
                                    }
                                    .buttonStyle(.plain)
                                    .frame(height: 40)
                                }
                            }
                        }
                        .padding(12)
                        .background(Color(NSColor.controlBackgroundColor).opacity(0.3))
                        .cornerRadius(10)
                    }
                } else if !database.getFrequentlyUsedEmojis(limit: 14).isEmpty {
                    // Recent emojis
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "face.smiling")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                            Text("Emojis")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.secondary)
                                .textCase(.uppercase)
                        }
                        .padding(.horizontal, 4)

                        LazyVGrid(columns: iconColumns, spacing: 12) {
                            ForEach(database.getFrequentlyUsedEmojis(limit: 14), id: \.self) { emoji in
                                if let emojiItem = database.getEmojiItem(for: emoji) {
                                    Button(action: {
                                        onEmojiSelected(emojiItem.emoji)
                                    }) {
                                        Text(emojiItem.emoji)
                                            .font(.system(size: 30))
                                    }
                                    .buttonStyle(.plain)
                                    .frame(height: 40)
                                }
                            }
                        }
                    }
                    .padding(12)
                    .background(Color(NSColor.controlBackgroundColor).opacity(0.3))
                    .cornerRadius(10)
                }

                // Empty state
                if !searchText.isEmpty {
                    // Search empty state
                    let hasAnyResults = !emojiSearchResults.isEmpty
                    if !hasAnyResults {
                        VStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 56))
                                .foregroundColor(.secondary.opacity(0.5))
                            Text(L("Không tìm thấy kết quả"))
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.secondary)
                            Text(L("Thử tìm kiếm với từ khóa khác"))
                                .font(.system(size: 12))
                                .foregroundColor(.secondary.opacity(0.7))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)
                    }
                } else if database.getFrequentlyUsedEmojis(limit: 1).isEmpty {
                    // Recent items empty state
                    VStack(spacing: 12) {
                        Image(systemName: "flame")
                            .font(.system(size: 56))
                            .foregroundColor(.secondary.opacity(0.5))
                        Text(L("Chưa có nội dung thường dùng"))
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.secondary)
                        Text(L("Emoji bạn dùng nhiều nhất\nsẽ hiển thị ở đây"))
                            .font(.system(size: 12))
                            .foregroundColor(.secondary.opacity(0.7))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 60)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        }
        .task {
            // Delay is required for nonactivating panels: the panel must become key
            // before SwiftUI's @FocusState can transfer focus to the text field.
            try? await Task.sleep(for: .milliseconds(50))
            guard !Task.isCancelled else { return }
            isSearchFocused = true
        }
        .task(id: searchText) {
            if searchText.isEmpty {
                emojiSearchResults = []
                return
            }

            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            await performSearch(query: searchText)
        }
    }

    // Perform search across all content types
    private func performSearch(query: String) async {
        // Search Emojis (cached to avoid repeated computation)
        emojiSearchResults = database.search(query)
    }


}
