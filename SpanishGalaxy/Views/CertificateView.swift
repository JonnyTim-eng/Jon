import SwiftUI

struct CertificateView: View {
    let levelId: String

    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var content: ContentService
    @Environment(\.dismiss) private var dismiss

    @State private var shareImage: UIImage?
    @State private var showShare = false

    private var level: Level? {
        content.content?.levels.first { $0.id == levelId }
    }

    private var name: String {
        let value = progress.state.userName.trimmingCharacters(in: .whitespaces)
        return value.isEmpty ? "Студент" : value
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    certificateCard
                        .padding(.horizontal)

                    if !progress.state.isPremium {
                        Text(progress.language.text(
                            ru: "Сертификат доступен после активации Premium",
                            es: "Certificado disponible tras activar Premium"
                        ))
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    }

                    Button {
                        export()
                    } label: {
                        Label(progress.language.text(ru: "Поделиться", es: "Compartir"),
                              systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle(progress.language.text(ru: "Сертификат", es: "Certificado"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(progress.language.text(ru: "Готово", es: "Listo")) {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showShare) {
                if let shareImage {
                    ShareSheet(items: [shareImage])
                }
            }
        }
    }

    private var certificateCard: some View {
        VStack(spacing: 16) {
            Image(systemName: "rosette")
                .font(.system(size: 54))
                .foregroundColor(.sgOrange)

            Text(progress.language.text(ru: "Сертификат", es: "Certificado"))
                .font(.title.bold())

            Text(progress.language.text(ru: "подтверждает, что", es: "certifica que"))
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text(name)
                .font(.title2.weight(.semibold))
                .foregroundColor(.sgBlue)

            Text(progress.language.text(
                ru: "успешно завершил(а) курс",
                es: "ha completado satisfactoriamente el curso"
            ))
            .font(.subheadline)

            Text(level.map { progress.language == .ru ? $0.titleRu : $0.titleEs } ?? levelId)
                .font(.title3.weight(.bold))
                .foregroundColor(.sgPurple)

            Divider().padding(.horizontal, 30)

            HStack {
                VStack(alignment: .leading) {
                    Text(progress.language.text(ru: "Уровень", es: "Nivel"))
                        .font(.caption).foregroundColor(.secondary)
                    Text(levelId).font(.headline)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text(progress.language.text(ru: "Дата", es: "Fecha"))
                        .font(.caption).foregroundColor(.secondary)
                    Text(Date(), style: .date).font(.headline)
                }
            }
            .padding(.horizontal, 8)

            Text("Spanish Galaxy")
                .font(.footnote.weight(.semibold))
                .foregroundColor(.secondary)
        }
        .padding(28)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.sgBlue.opacity(0.35), lineWidth: 3)
        )
        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 6)
    }

    private func export() {
        let renderer = ImageRenderer(content: certificateCard)
        renderer.scale = UIScreen.main.scale
        shareImage = renderer.uiImage
        if shareImage != nil {
            showShare = true
        }
    }
}
