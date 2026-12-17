import SwiftUI

struct PaywallView: View {
    @EnvironmentObject private var store: StoreService
    @EnvironmentObject private var progress: ProgressStore
    @Environment(\.dismiss) private var dismiss

    private var lang: AppLanguage { progress.language }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 56))
                        .foregroundColor(.sgOrange)

                    Text(lang.text(ru: "Spanish Galaxy Premium", es: "Spanish Galaxy Premium"))
                        .font(.title.bold())

                    VStack(alignment: .leading, spacing: 10) {
                        FeatureRow(text: lang.text(ru: "Весь курс A0–A2 без ограничений",
                                                   es: "Todo el curso A0–A2 sin límites"))
                        FeatureRow(text: lang.text(ru: "Бесконечные жизни",
                                                   es: "Vidas ilimitadas"))
                        FeatureRow(text: lang.text(ru: "Аудирование от носителей",
                                                   es: "Audio de hablantes nativos"))
                        FeatureRow(text: lang.text(ru: "Неограниченные подсказки",
                                                   es: "Pistas ilimitadas"))
                        FeatureRow(text: lang.text(ru: "Именной сертификат каждого уровня",
                                                   es: "Certificado nominal de cada nivel"))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(uiColor: .secondarySystemGroupedBackground))
                    .cornerRadius(18)

                    ForEach(PremiumPlan.allCases) { plan in
                        planCard(plan)
                    }

                    if let message = store.statusMessage {
                        Text(message)
                            .font(.footnote)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    Button {
                        Task { await store.restore() }
                    } label: {
                        Text(lang.text(ru: "Восстановить покупки", es: "Restaurar compras"))
                    }
                    .buttonStyle(.bordered)

                    Text(lang.text(
                        ru: "Оплата списывается с Apple ID. Подписка продлевается автоматически, если не отключена за 24 часа до окончания.",
                        es: "El pago se carga a tu Apple ID. La suscripción se renueva automáticamente si no se cancela 24 h antes."
                    ))
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                }
                .padding()
            }
            .navigationTitle(lang.text(ru: "Premium", es: "Premium"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(lang.text(ru: "Закрыть", es: "Cerrar")) { dismiss() }
                }
            }
        }
        .task {
            if store.products.isEmpty {
                await store.loadProducts()
            }
        }
        .onChange(of: store.purchasedIDs) { newValue in
            if !newValue.isEmpty {
                progress.setPremium(true)
            }
        }
    }

    private func planCard(_ plan: PremiumPlan) -> some View {
        let isPurchased = store.isPurchased(plan)
        let product = store.products.first { $0.id == plan.productId }
        let price = product?.displayPrice ?? plan.subtitleRu

        return SGCard {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(plan.titleRu).font(.headline)
                        if let badge = plan.badge {
                            Text(badge)
                                .font(.caption2.weight(.bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.sgOrange)
                                .cornerRadius(8)
                        }
                    }
                    Text(price).font(.subheadline).foregroundColor(.secondary)
                }
                Spacer()
                if isPurchased {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.sgGreen)
                        .font(.title2)
                } else {
                    Button {
                        Task {
                            if await store.purchase(plan) {
                                progress.setPremium(true)
                            }
                        }
                    } label: {
                        Text(lang.text(ru: "Купить", es: "Comprar"))
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.sgBlue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    .buttonStyle(.plain)
                    .disabled(store.isWorking)
                }
            }
        }
    }
}

private struct FeatureRow: View {
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill").foregroundColor(.sgGreen)
            Text(text).font(.subheadline)
        }
    }
}
