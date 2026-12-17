import SwiftUI

struct RootView: View {
    @EnvironmentObject private var content: ContentService
    @EnvironmentObject private var progress: ProgressStore
    @StateObject private var store = StoreService()
    @State private var showPaywall = false

    var body: some View {
        Group {
            if let error = content.errorMessage {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 48))
                        .foregroundColor(.sgOrange)
                    Text(error)
                        .multilineTextAlignment(.center)
                    Button("Повторить") { content.load() }
                        .buttonStyle(.borderedProminent)
                }
                .padding()
            } else if content.content != nil {
                TabView {
                    NavigationStack {
                        CourseView()
                    }
                    .tabItem {
                        Label(progress.language.text(ru: "Курс", es: "Curso"), systemImage: "book.fill")
                    }

                    NavigationStack {
                        DictionaryView()
                    }
                    .tabItem {
                        Label(progress.language.text(ru: "Словарь", es: "Diccionario"), systemImage: "square.grid.2x2.fill")
                    }

                    NavigationStack {
                        ProfileView(showPaywall: $showPaywall)
                    }
                    .tabItem {
                        Label(progress.language.text(ru: "Профиль", es: "Perfil"), systemImage: "person.fill")
                    }
                }
                .sheet(isPresented: $showPaywall) {
                    PaywallView()
                        .environmentObject(store)
                        .environmentObject(progress)
                }
            } else {
                ProgressView()
            }
        }
        .task {
            await store.loadProducts()
            if let first = store.products.first {
                _ = first
            }
        }
    }
}
