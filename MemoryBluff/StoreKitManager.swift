//
//  StoreKitManager.swift
//  MemoryBluff
//
//  Created by Michael Chen on 3/23/26.
//

// StoreKitManager.swift
// Memory Bluff – StoreKit 2 purchase manager

import StoreKit
import SwiftUI
import Combine

@MainActor
class StoreKitManager: ObservableObject {
    static let shared = StoreKitManager()

    @Published var lifetimeProduct: Product? = nil
    @Published var monthlyProduct: Product? = nil
    @Published var isLoading = false
    @Published var errorMessage: String? = nil

    private var transactionListener: Task<Void, Error>?

    private init() {
        transactionListener = listenForTransactions()
        Task {
            await loadProducts()
            await checkExistingEntitlements()
        }
    }

    deinit { transactionListener?.cancel() }

    // MARK: - Load products

    func loadProducts() async {
        do {
            let products = try await Product.products(for: [
                PackManager.premiumProductID,
                PackManager.premiumMonthlyProductID
            ])
            for product in products {
                if product.id == PackManager.premiumProductID {
                    lifetimeProduct = product
                } else if product.id == PackManager.premiumMonthlyProductID {
                    monthlyProduct = product
                }
            }
        } catch {
            errorMessage = "Couldn't load products: \(error.localizedDescription)"
        }
    }

    // MARK: - Purchase

    func purchase(_ productID: String) async -> Bool {
        guard let product = productID == PackManager.premiumProductID
                ? lifetimeProduct : monthlyProduct else {
            errorMessage = "Product not available. Check your connection."
            return false
        }

        isLoading = true
        defer { isLoading = false }
        errorMessage = nil

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await transaction.finish()
                PackManager.shared.unlockPremium()
                return true
            case .userCancelled:
                return false
            case .pending:
                errorMessage = "Purchase is pending approval."
                return false
            @unknown default:
                return false
            }
        } catch {
            errorMessage = "Purchase failed: \(error.localizedDescription)"
            return false
        }
    }

    // MARK: - Restore

    func restore() async -> Bool {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil

        do {
            try await AppStore.sync()
            for await result in Transaction.currentEntitlements {
                if let transaction = try? checkVerified(result) {
                    if transaction.productID == PackManager.premiumProductID ||
                       transaction.productID == PackManager.premiumMonthlyProductID {
                        await transaction.finish()
                        PackManager.shared.unlockPremium()
                        return true
                    }
                }
            }
            errorMessage = "No previous purchase found."
            return false
        } catch {
            errorMessage = "Restore failed: \(error.localizedDescription)"
            return false
        }
    }

    // MARK: - Check existing entitlements on launch

    func checkExistingEntitlements() async {
        for await result in Transaction.currentEntitlements {
            if let transaction = try? checkVerified(result) {
                if transaction.productID == PackManager.premiumProductID ||
                   transaction.productID == PackManager.premiumMonthlyProductID {
                    PackManager.shared.unlockPremium()
                }
            }
        }
    }

    // MARK: - Listen for transactions

    private func listenForTransactions() -> Task<Void, Error> {
        Task.detached {
            for await result in Transaction.updates {
                do {
                    let transaction = try await self.checkVerified(result)
                    if transaction.productID == PackManager.premiumProductID ||
                       transaction.productID == PackManager.premiumMonthlyProductID {
                        await MainActor.run { PackManager.shared.unlockPremium() }
                    }
                    await transaction.finish()
                } catch {}
            }
        }
    }

    // MARK: - Verify

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified(_, let error): throw error
        case .verified(let value): return value
        }
    }

    // MARK: - Display prices (real from App Store or fallback)

    var lifetimeDisplayPrice: String {
        lifetimeProduct?.displayPrice ?? PackManager.premiumPrice
    }
    var monthlyDisplayPrice: String {
        monthlyProduct?.displayPrice ?? PackManager.premiumMonthlyPrice
    }
}
