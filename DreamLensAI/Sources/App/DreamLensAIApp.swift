import SwiftUI
import RevenueCat

@main
struct DreamLensAIApp: App {
    @StateObject private var subscriptionService = SubscriptionService.shared
    let persistenceController = PersistenceController.shared

    init() {
        let isTesting = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
        if !isTesting {
            if let key = Bundle.main.object(forInfoDictionaryKey: "RevenueCatAPIKey") as? String,
               !key.isEmpty, !key.hasPrefix("REPLACE_WITH") {
                Purchases.configure(withAPIKey: key)
                Purchases.shared.delegate = AppPurchasesDelegate.shared
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(subscriptionService)
        }
    }
}

class AppPurchasesDelegate: NSObject, PurchasesDelegate {
    static let shared = AppPurchasesDelegate()
    func purchases(_ purchases: Purchases, receivedUpdated customerInfo: CustomerInfo) {
        Task { @MainActor in
            SubscriptionService.shared.updateStatus(from: customerInfo)
        }
    }
}
