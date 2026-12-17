import SwiftUI

struct LessonView: View {
    let lesson: Lesson

    @EnvironmentObject private var content: ContentService
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.presentationMode) private var presentationMode

    @State private var index = 0
    @State private var selectedWordId: String?
    @State private var builtIndices: [Int] = []
    @State private var feedback: Feedback?
    @State private var showTheory = true
    @State private var hintRevealed = false
    @State private var finished = false
    @State private var correctCount = 0
    @State private var showCertificate = false

    private var lang: AppLanguage { progress.language }
    private var exercises: [Exercise] { content.exercises(for: lesson) }
    private var current: Exercise? {
        guard exercises.indices.contains(index) else { return nil }
        return exercises[index]
    }

    var body: some View {
        Group {
            if finished {
                completionView
            } else if let exercise = current {
                ScrollView {
                    VStack(spacing: 16) {
                        theoryCard
                        progressHeader
                        questionCard(exercise)
                        if let feedback {
                            feedbackView(feedback)
                        }
                        if progress.state.hearts <= 0 {
                            noHeartsView
                        }
                    }
                    .padding()
                }
            } else {
                ProgressView()
            }
        }
        .navigationTitle(lang == .ru ? lesson.titleRu : lesson.titleEs)
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: index) { _ in resetExercise() }
        .sheet(isPresented: $showCertificate) {
            CertificateView(levelId: lesson.levelId)
                .environmentObject(progress)
        }
    }

    // MARK: - Теория

    private var theoryCard: some View {
        SGCard {
            Button {
                withAnimation { showTheory.toggle() }
            } label: {
                HStack {
                    Label(lang.text(ru: "Формула урока", es: "Fórmula de la lección"),
                          systemImage: "lightbulb.fill")
                        .foregroundColor(.sgOrange)
                    Spacer()
                    Image(systemName: showTheory ? "chevron.up" : "chevron.down")
                        .foregroundColor(.secondary)
                }
            }

            if showTheory {
                Divider()
                Text(lang == .ru ? lesson.theoryRu : lesson.theoryEs)
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(lesson.formula)
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.sgBlue)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 4)

                if let sample = content.words(in: lesson).first {
                    Button {
                        speech.speak(sample.es)
                    } label: {
                        Label(lang.text(ru: "Послушать пример", es: "Escuchar ejemplo"),
                              systemImage: "speaker.wave.2.fill")
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }

    private var progressHeader: some View {
        HStack {
            ProgressView(value: Double(index), total: Double(max(exercises.count, 1)))
                .tint(.sgBlue)
            Text("\(min(index + 1, exercises.count)) / \(exercises.count)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    // MARK: - Вопрос

    private func questionCard(_ exercise: Exercise) -> some View {
        SGCard {
            HStack {
                Text(kindTitle(exercise.kind))
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.sgPurple)
                Spacer()
                Image(systemName: "heart.fill")
                    .foregroundColor(.red)
                Text("\(progress.state.hearts)")
                    .font(.caption.weight(.semibold))
            }

            Text(lang == .ru ? exercise.promptRu : exercise.promptEs)
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 8)

            if exercise.kind == .listen, let audio = exercise.audioEs {
                Button {
                    speech.speak(audio)
                } label: {
                    Label(lang.text(ru: "Послушать", es: "Escuchar"),
                          systemImage: "speaker.wave.3.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .padding(.top, 8)
            }

            if exercise.kind == .build {
                buildView(exercise)
            } else {
                optionsView(exercise)
            }

            HStack(spacing: 12) {
                Button {
                    guard progress.useHint() else { return }
                    hintRevealed = true
                } label: {
                    Label(lang.text(ru: "Подсказка", es: "Pista"), systemImage: "lightbulb")
                }
                .buttonStyle(.bordered)
                .disabled(hintRevealed)

                SGButton(title: lang.text(ru: "Проверить", es: "Comprobar"),
                         color: .sgBlue) {
                    check(exercise)
                }
                .disabled(!hasAnswer(exercise) || feedback != nil)
            }

            if hintRevealed {
                Text(hintText(exercise))
                    .font(.footnote)
                    .foregroundColor(.sgOrange)
            }
        }
    }

    private func optionsView(_ exercise: Exercise) -> some View {
        let options = content.optionWords(for: exercise)
        let primary: (Word) -> String = exercise.kind == .reverse ? { $0.es } : { $0.ru }
        let secondary: (Word) -> String = exercise.kind == .reverse ? { $0.ru } : { $0.es }
        return LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            ForEach(options) { word in
                let isSelected = selectedWordId == word.id
                Button {
                    selectedWordId = word.id
                    speech.speak(word.es)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(primary(word))
                            .font(.subheadline.weight(.semibold))
                        Text(secondary(word))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background(isSelected ? Color.sgBlue.opacity(0.15) : Color(uiColor: .tertiarySystemGroupedBackground))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? Color.sgBlue : Color.clear, lineWidth: 2)
                    )
                }
                .buttonStyle(.plain)
                .disabled(feedback != nil)
            }
        }
    }

    private func buildView(_ exercise: Exercise) -> some View {
        let tokens = exercise.tokens ?? []
        return VStack(spacing: 12) {
            Text(builtIndices.map { tokens[$0] }.joined(separator: " "))
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 44)
                .padding(8)
                .background(Color(uiColor: .tertiarySystemGroupedBackground))
                .cornerRadius(12)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
                ForEach(tokens.indices, id: \.self) { i in
                    Button {
                        if !builtIndices.contains(i) {
                            builtIndices.append(i)
                        }
                    } label: {
                        Text(tokens[i])
                            .font(.subheadline)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(builtIndices.contains(i)
                                        ? Color.gray.opacity(0.2)
                                        : Color.sgBlue.opacity(0.12))
                            .cornerRadius(10)
                    }
                    .buttonStyle(.plain)
                    .disabled(builtIndices.contains(i) || feedback != nil)
                }
            }

            if !builtIndices.isEmpty {
                Button(lang.text(ru: "Очистить", es: "Borrar")) {
                    builtIndices.removeAll()
                }
                .buttonStyle(.bordered)
            }
        }
    }

    // MARK: - Логика

    private func kindTitle(_ kind: ExerciseKind) -> String {
        switch kind {
        case .choose: return lang.text(ru: "Переведи", es: "Traduce")
        case .reverse: return lang.text(ru: "Найди испанский", es: "Encuentra en español")
        case .listen: return lang.text(ru: "Аудирование", es: "Comprensión auditiva")
        case .build: return lang.text(ru: "Собери фразу", es: "Ordena la frase")
        }
    }

    private func hasAnswer(_ exercise: Exercise) -> Bool {
        if exercise.kind == .build {
            return !builtIndices.isEmpty
        }
        return selectedWordId != nil
    }

    private func check(_ exercise: Exercise) {
        let isCorrect: Bool
        if exercise.kind == .build {
            let tokens = exercise.tokens ?? []
            let answer = builtIndices.map { tokens[$0] }.joined(separator: " ")
            isCorrect = answer == exercise.answer
        } else {
            isCorrect = selectedWordId == exercise.answerId
        }

        if isCorrect {
            correctCount += 1
            if let wid = exercise.wordId {
                progress.state.learnedWords.insert(wid)
            }
            feedback = .correct
            speech.speak(exercise.answerId.flatMap { content.wordsById[$0]?.es } ?? exercise.answer ?? "")
        } else {
            progress.loseHeart()
            let answerText = exercise.answerId.flatMap { content.wordsById[$0]?.es } ?? exercise.answer ?? "—"
            feedback = .wrong(answer: answerText)
        }
    }

    private func next() {
        if index + 1 >= exercises.count {
            progress.completeLesson(lesson)
            withAnimation { finished = true }
        } else {
            index += 1
        }
    }

    private func resetExercise() {
        selectedWordId = nil
        builtIndices.removeAll()
        feedback = nil
        hintRevealed = false
    }

    private func hintText(_ exercise: Exercise) -> String {
        let id = exercise.answerId ?? exercise.wordId
        if let id, let word = content.wordsById[id] {
            return "\(word.es) — \(word.ru)"
        }
        return exercise.answer ?? "—"
    }

    // MARK: - Обратная связь

    private func feedbackView(_ feedback: Feedback) -> some View {
        SGCard {
            switch feedback {
            case .correct:
                HStack {
                    Image(systemName: "checkmark.circle.fill").foregroundColor(.sgGreen)
                    Text(lang.text(ru: "Верно!", es: "¡Correcto!")).fontWeight(.semibold)
                    Spacer()
                    SGButton(title: lang.text(ru: "Дальше", es: "Siguiente"), color: .sgGreen) {
                        next()
                    }
                    .frame(width: 140)
                }
            case .wrong(let answer):
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "xmark.circle.fill").foregroundColor(.red)
                        Text(lang.text(ru: "Не совсем", es: "Casi")).fontWeight(.semibold)
                    }
                    Text("\(lang.text(ru: "Правильно", es: "Correcto")): \(answer)")
                    SGButton(title: lang.text(ru: "Дальше", es: "Siguiente"), color: .sgOrange) {
                        next()
                    }
                }
            }
        }
    }

    private var noHeartsView: some View {
        SGCard {
            VStack(spacing: 10) {
                Text(lang.text(ru: "Жизни закончились", es: "Sin vidas"))
                    .font(.headline)
                SGButton(title: lang.text(ru: "Восстановить", es: "Recargar"), color: .sgOrange) {
                    progress.refillHearts()
                }
                Button(lang.text(ru: "Или открыть Premium", es: "O abrir Premium")) {
                    // opens via Profile tab paywall
                }
                .font(.footnote)
            }
        }
    }

    // MARK: - Завершение

    private var completionView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "trophy.fill")
                .font(.system(size: 72))
                .foregroundColor(.sgOrange)
            Text(lang.text(ru: "Урок пройден!", es: "¡Lección completada!"))
                .font(.largeTitle.bold())
            Text("\(lang.text(ru: "Правильных ответов", es: "Respuestas correctas")): \(correctCount) / \(exercises.count)")
                .foregroundColor(.secondary)

            if progress.state.isPremium {
                Button {
                    showCertificate = true
                } label: {
                    Label(lang.text(ru: "Получить сертификат", es: "Obtener certificado"),
                          systemImage: "rosette")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)
            } else {
                VStack(spacing: 8) {
                    Text(lang.text(ru: "Сертификат доступен в Premium",
                                   es: "Certificado disponible en Premium"))
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    NavigationLink(lang.text(ru: "Открыть Profile → Premium",
                                             es: "Abrir Perfil → Premium")) {
                        ProfileView(showPaywall: .constant(true))
                    }
                    .font(.footnote)
                }
            }

            SGButton(title: lang.text(ru: "К курсу", es: "Al curso"), color: .sgBlue) {
                presentationMode.wrappedValue.dismiss()
            }
            .padding(.horizontal)
            Spacer()
        }
        .padding()
    }

    private enum Feedback {
        case correct
        case wrong(answer: String)
    }
}
