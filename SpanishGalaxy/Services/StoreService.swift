import Foundation
import StoreKit

@MainActor
final class StoreService: ObservableObject {
    @Published private(set) var products: [Product] = []
    @Published private(set) var purchasedIDs: Set<String> = []
    @Published private(set) var statusMessage: String?
    @Published private(set) var isWorking = false

    private var updateListener: Task<Void, Error>?

    init() {
        updateListener = Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard let self else { return }
                if case .verified(let transaction) = result {
                    await self.handle(transaction: transaction)
                }
            }
        }
    }

    deinit {
        updateListener?.cancel()
    }

    func loadProducts() async {
        let ids = PremiumPlan.allCases.map(\.productId)
        do {
            products = try await Product.products(for: ids)
        } catch {
            statusMessage = "Не удалось загрузить тарифы: \(error.localizedDescription)"
        }
    }

    func purchase(_ plan: PremiumPlan) async -> Bool {
        isWorking = true
        defer { isWorking = false }

        let product: Product
        if let found = products.first(where: { $0.id == plan.productId }) {
            product = found
        } else {
            do {
                products = try await Product.products(for: [plan.productId])
                guard let found = products.first(where: { $0.id == plan.productId }) else {
                    statusMessage = "Товар не найден в App Store Connect"
                    return false
                }
                product = found
            } catch {
                statusMessage = error.localizedDescription
                return false
            }
        }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                guard case .verified(let transaction) = verification else {
                    statusMessage = "Покупка не подтверждена"
                    return false
                }
                await handle(transaction: transaction)
                return true
            case .userCancelled:
                statusMessage = "Покупка отменена"
                return false
            case .pending:
                statusMessage = "Ожидаем подтверждения оплаты"
                return false
            @unknown default:
                return false
            }
        } catch {
            statusMessage = error.localizedDescription
            return false
        }
    }

    func restore() async {
        isWorking = true
        defer { isWorking = false }
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                await handle(transaction: transaction)
            }
        }
    }

    private func handle(transaction: Transaction) async {
        purchasedIDs.insert(transaction.productID)
        await transaction.finish()
    }

    func isPurchased(_ plan: PremiumPlan) -> Bool {
        purchasedIDs.contains(plan.productId)
    }
}
