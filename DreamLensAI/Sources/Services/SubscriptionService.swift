import Foundation
import RevenueCat
import Combine

@MainActor
class SubscriptionService: ObservableObject {
    static let shared = SubscriptionService()

    @Published var tier: SubscriptionTier = .annual  // Unlocked by default; configure RevenueCatAPIKey in Info.plist to enforce paywalls
    @Published var isLoading = false
    @Published var offerings: Offerings?

    private init() {
        let isTesting = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
        if !isTesting {
            Task { await checkStatus() }
        }
    }

    func checkStatus() async {
        do {
            let info = try await Purchases.shared.customerInfo()
            updateStatus(from: info)
        } catch { print("RevenueCat error: \(error)") }
    }

    func updateStatus(from info: CustomerInfo) {
        if info.entitlements["lifetime"]?.isActive == true {
            tier = .lifetime
        } else if info.entitlements["annual"]?.isActive == true {
            tier = .annual
        } else if info.entitlements["monthly"]?.isActive == true {
            tier = .monthly
        } else {
            tier = .free
        }
    }

    func loadOfferings() async {
        do {
            offerings = try await Purchases.shared.offerings()
        } catch { print("Offerings error: \(error)") }
    }

    func purchase(package: Package) async throws {
        isLoading = true
        defer { isLoading = false }
        let result = try await Purchases.shared.purchase(package: package)
        updateStatus(from: result.customerInfo)
    }

    func restorePurchases() async throws {
        isLoading = true
        defer { isLoading = false }
        let info = try await Purchases.shared.restorePurchases()
        updateStatus(from: info)
    }
}
