import SwiftUI

struct DictionaryView: View {
    @EnvironmentObject private var content: ContentService
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var speech: SpeechService

    @State private var search = ""
    @State private var selectedCategory: String?
    @State private var favoritesOnly = false

    private var lang: AppLanguage { progress.language }

    private var categories: [Category] {
        content.content?.categories ?? []
    }

    private var words: [Word] {
        var result = content.content?.words ?? []

        if favoritesOnly {
            result = result.filter { progress.state.favoriteWords.contains($0.id) }
        } else if let selectedCategory {
            result = result.filter { $0.categoryId == selectedCategory }
        }

        let query = search.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !query.isEmpty {
            result = result.filter {
                $0.es.lowercased().contains(query) || $0.ru.lowercased().contains(query)
            }
        }
        return result
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                TextField(lang.text(ru: "Поиск слова", es: "Buscar palabra"), text: $search)
                if !search.isEmpty {
                    Button {
                        search = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill").foregroundColor(.secondary)
                    }
                }
            }
            .padding(12)
            .background(Color(uiColor: .secondarySystemGroupedBackground))
            .cornerRadius(12)
            .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(title: lang.text(ru: "Все", es: "Todos"),
                               isSelected: selectedCategory == nil && !favoritesOnly) {
                        selectedCategory = nil
                        favoritesOnly = false
                    }
                    FilterChip(title: lang.text(ru: "Избранное", es: "Favoritos"),
                               isSelected: favoritesOnly) {
                        favoritesOnly.toggle()
                        if favoritesOnly { selectedCategory = nil }
                    }
                    ForEach(categories) { category in
                        FilterChip(title: "\(category.icon) \(lang == .ru ? category.titleRu : category.titleEs)",
                                   isSelected: selectedCategory == category.id && !favoritesOnly) {
                            selectedCategory = category.id
                            favoritesOnly = false
                        }
                    }
                }
                .padding(.horizontal)
            }

            List {
                Section {
                    ForEach(words) { word in
                        WordRow(word: word)
                    }
                } header: {
                    Text("\(lang.text(ru: "Слов", es: "Palabras")): \(words.count)")
                }
            }
            .listStyle(.plain)
        }
        .navigationTitle(lang.text(ru: "Словарь", es: "Diccionario"))
    }
}

private struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? Color.sgBlue : Color(uiColor: .tertiarySystemGroupedBackground))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
        .buttonStyle(.plain)
    }
}

private struct WordRow: View {
    let word: Word
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var speech: SpeechService

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(word.es)
                    .font(.headline)
                Text(word.ru)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Spacer()
            if progress.state.learnedWords.contains(word.id) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.sgGreen)
            }
            Button {
                speech.speak(word.es)
            } label: {
                Image(systemName: "speaker.wave.2.fill")
                    .foregroundColor(.sgBlue)
            }
            .buttonStyle(.borderless)

            Button {
                progress.toggleFavorite(word.id)
            } label: {
                Image(systemName: progress.state.favoriteWords.contains(word.id)
                      ? "star.fill" : "star")
                    .foregroundColor(.sgOrange)
            }
            .buttonStyle(.borderless)
        }
        .padding(.vertical, 4)
        .swipeActions(edge: .leading) {
            Button {
                speech.speak(word.es)
            } label: {
                Label("Play", systemImage: "speaker.wave.2.fill")
            }
            .tint(.sgBlue)
        }
    }
}
