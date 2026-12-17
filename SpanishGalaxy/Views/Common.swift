import Foundation
import SwiftUI

extension AppLanguage {
    func text(ru: String, es: String) -> String {
        self == .ru ? ru : es
    }
}

extension Color {
    static let sgBlue = Color(red: 0.12, green: 0.35, blue: 0.86)
    static let sgPurple = Color(red: 0.42, green: 0.24, blue: 0.78)
    static let sgGreen = Color(red: 0.16, green: 0.70, blue: 0.42)
    static let sgOrange = Color(red: 0.98, green: 0.55, blue: 0.16)
    static let sgBackground = Color(uiColor: .systemGroupedBackground)
}

struct SGButton: View {
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(color)
                .cornerRadius(14)
        }
    }
}

struct SGCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .background(Color(uiColor: .secondarySystemGroupedBackground))
            .cornerRadius(18)
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
