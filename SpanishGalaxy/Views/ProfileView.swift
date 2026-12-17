import SwiftUI

struct ProfileView: View {
    @Binding var showPaywall: Bool

    @EnvironmentObject private var content: ContentService
    @EnvironmentObject private var progress: ProgressStore

    @State private var certificateLevel: String?
    @State private var showResetConfirm = false

    private var lang: AppLanguage { progress.language }

    var body: some View {
        List {
            Section {
                HStack(spacing: 14) {
                    ZStack {
                        Circle().fill(Color.sgBlue.opacity(0.15)).frame(width: 60, height: 60)
                        Text(initials)
                            .font(.title2.weight(.bold))
                            .foregroundColor(.sgBlue)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        TextField(lang.text(ru: "Твоё имя", es: "Tu nombre"), text: $progress.state.userName)
                            .font(.headline)
                        Text(progress.state.isPremium
                             ? lang.text(ru: "Premium активен", es: "Premium activo")
                             : lang.text(ru: "Бесплатный доступ", es: "Acceso gratuito"))
                            .font(.caption)
                            .foregroundColor(progress.state.isPremium ? .sgGreen : .secondary)
                    }
                }
                .padding(.vertical, 6)
            }

            Section {
                HStack {
                    StatBox(value: "\(progress.totalCompleted)",
                            label: lang.text(ru: "уроков", es: "lecciones"), color: .sgBlue)
                    StatBox(value: "\(progress.totalLearnedWords)",
                            label: lang.text(ru: "слов", es: "palabras"), color: .sgGreen)
                    StatBox(value: "\(progress.state.hearts)",
                            label: lang.text(ru: "жизней", es: "vidas"), color: .sgOrange)
                }
            } header: {
                Text(lang.text(ru: "Прогресс", es: "Progreso"))
            }

            Section {
                Picker(lang.text(ru: "Язык интерфейса", es: "Idioma de la interfaz"),
                       selection: $progress.language) {
                    ForEach(AppLanguage.allCases) { language in
                        Text(language.label).tag(language)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section {
                Button {
                    showPaywall = true
                } label: {
                    Label(progress.state.isPremium
                          ? lang.text(ru: "Управление Premium", es: "Gestionar Premium")
                          : lang.text(ru: "Открыть Premium", es: "Abrir Premium"),
                          systemImage: "crown.fill")
                        .foregroundColor(.sgOrange)
                }

                Button {
                    progress.refillHearts()
                } label: {
                    Label(lang.text(ru: "Восстановить жизни", es: "Recargar vidas"),
                          systemImage: "heart.fill")
                        .foregroundColor(.red)
                }
            } header: {
                Text(lang.text(ru: "Возможности", es: "Funciones"))
            }

            Section {
                ForEach(content.content?.levels ?? []) { level in
                    Button {
                        certificateLevel = level.id
                    } label: {
                        HStack {
                            Image(systemName: "rosette").foregroundColor(.sgPurple)
                            Text(lang == .ru ? level.titleRu : level.titleEs)
                            Spacer()
                            Image(systemName: "chevron.right").foregroundColor(.secondary)
                        }
                    }
                    .disabled(!levelFullyCompleted(level))
                }
            } header: {
                Text(lang.text(ru: "Сертификаты", es: "Certificados"))
            } footer: {
                Text(lang.text(ru: "Выдаётся после прохождения всех уроков уровня и доступа Premium.",
                               es: "Se entrega al completar todos los lecciones del nivel y con Premium."))
            }

            Section {
                Button(role: .destructive) {
                    showResetConfirm = true
                } label: {
                    Label(lang.text(ru: "Сбросить прогресс", es: "Restablecer progreso"),
                          systemImage: "arrow.counterclockwise")
                }
            }
        }
        .navigationTitle(lang.text(ru: "Профиль", es: "Perfil"))
        .sheet(item: $certificateLevel) { levelId in
            CertificateView(levelId: levelId)
                .environmentObject(progress)
        }
        .alert(lang.text(ru: "Сбросить прогресс?", es: "¿Restablecer progreso?"),
               isPresented: $showResetConfirm) {
            Button(lang.text(ru: "Сбросить", es: "Restablecer"), role: .destructive) {
                progress.reset()
            }
            Button(lang.text(ru: "Отмена", es: "Cancelar"), role: .cancel) {}
        }
    }

    private var initials: String {
        let name = progress.state.userName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return "SG" }
        return name.prefix(1).uppercased()
    }

    private func levelFullyCompleted(_ level: Level) -> Bool {
        level.lessonIds.allSatisfy { progress.isLessonCompleted($0) }
    }
}

private struct StatBox: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.title2.weight(.bold)).foregroundColor(color)
            Text(label).font(.caption).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
