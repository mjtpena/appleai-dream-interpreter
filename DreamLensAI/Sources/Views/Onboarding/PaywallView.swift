import SwiftUI
import RevenueCat

struct PaywallView: View {
    @EnvironmentObject private var subscriptionService: SubscriptionService
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPackage: Package?
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            StarfieldBackground()
            ScrollView {
                VStack(spacing: 28) {
                    Image(systemName: "moon.stars.fill")
                        .font(.system(size: 60)).foregroundStyle(.yellow)
                        .padding(.top, 48)
                    Text("Unlock Your Dream Universe")
                        .font(.largeTitle.bold()).foregroundStyle(.white)
                        .multilineTextAlignment(.center)

                    VStack(alignment: .leading, spacing: 12) {
                        FeatureRow(icon: "infinity", text: "Unlimited dream interpretations")
                        FeatureRow(icon: "chart.bar.fill", text: "Weekly pattern insights")
                        FeatureRow(icon: "bubble.left.and.bubble.right.fill", text: "Chat with Luna, your dream guide")
                        FeatureRow(icon: "book.fill", text: "Full dream symbol dictionary")
                        FeatureRow(icon: "person.fill", text: "Dream archetype personality report")
                    }
                    .padding()
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(16)

                    if let offering = subscriptionService.offerings?.current {
                        VStack(spacing: 12) {
                            ForEach(offering.availablePackages, id: \.identifier) { pkg in
                                PricingCard(package: pkg, isSelected: selectedPackage?.identifier == pkg.identifier) {
                                    selectedPackage = pkg
                                }
                            }
                        }
                    } else {
                        ProgressView().tint(.yellow)
                    }

                    if let error = errorMessage {
                        Text(error).foregroundStyle(.red).font(.caption).multilineTextAlignment(.center)
                    }

                    Button(isLoading ? "Processing..." : "Continue") {
                        guard let pkg = selectedPackage else { return }
                        Task {
                            isLoading = true
                            defer { isLoading = false }
                            do { try await subscriptionService.purchase(package: pkg); dismiss() }
                            catch { errorMessage = error.localizedDescription }
                        }
                    }
                    .buttonStyle(GoldButtonStyle())
                    .padding(.horizontal, 32)
                    .disabled(selectedPackage == nil || isLoading)

                    Button("Restore Purchases") {
                        Task { try? await subscriptionService.restorePurchases(); dismiss() }
                    }
                    .foregroundStyle(.white.opacity(0.6))
                    .font(.subheadline)

                    Button("Maybe later") { dismiss() }
                        .foregroundStyle(.white.opacity(0.4)).font(.caption)
                        .padding(.bottom, 32)
                }
                .padding()
            }
        }
        .preferredColorScheme(.dark)
        .task { await subscriptionService.loadOfferings() }
    }
}

struct FeatureRow: View {
    let icon: String; let text: String
    var body: some View {
        HStack {
            Image(systemName: icon).foregroundStyle(.yellow).frame(width: 24)
            Text(text).foregroundStyle(.white)
            Spacer()
        }
    }
}

struct PricingCard: View {
    let package: Package
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading) {
                    Text(package.storeProduct.localizedTitle).font(.headline).foregroundStyle(.white)
                    Text(package.storeProduct.localizedPriceString).font(.subheadline).foregroundStyle(.yellow)
                }
                Spacer()
                if isSelected { Image(systemName: "checkmark.circle.fill").foregroundStyle(.yellow) }
            }
            .padding()
            .background(isSelected ? Color.yellow.opacity(0.2) : Color.white.opacity(0.08))
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(isSelected ? Color.yellow : Color.clear, lineWidth: 1.5))
        }
    }
}
