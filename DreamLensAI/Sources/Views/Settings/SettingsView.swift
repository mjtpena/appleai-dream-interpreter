import SwiftUI

struct SettingsView: View {
    @AppStorage("userName") private var userName = ""
    @State private var openAIKey = ""
    @EnvironmentObject private var subscriptionService: SubscriptionService

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0D1B2A").ignoresSafeArea()
                Form {
                    Section("Profile") {
                        HStack {
                            Text("Name")
                            Spacer()
                            TextField("Your name", text: $userName).multilineTextAlignment(.trailing).foregroundStyle(.yellow)
                        }
                    }
                    .listRowBackground(Color(hex: "1A2B3C"))

                    Section("API Configuration") {
                        SecureField("OpenAI API Key", text: $openAIKey)
                            .foregroundStyle(.yellow)
                            .onChange(of: openAIKey) { _, newValue in
                                KeychainService.shared.save(newValue, forKey: "openAIKey")
                            }
                        Text("Required for AI dream interpretations. Get yours at platform.openai.com")
                            .font(.caption).foregroundStyle(.white.opacity(0.5))
                    }
                    .listRowBackground(Color(hex: "1A2B3C"))

                    Section("Subscription") {
                        HStack {
                            Text("Plan")
                            Spacer()
                            Text(subscriptionService.tier.rawValue.capitalized).foregroundStyle(.yellow)
                        }
                        Button("Manage Subscription") {
                            Task { try? await subscriptionService.restorePurchases() }
                        }.foregroundStyle(.yellow)
                    }
                    .listRowBackground(Color(hex: "1A2B3C"))

                    Section("Legal") {
                        Link("Privacy Policy", destination: URL(string: "https://datachainconsulting.com/privacy")!)
                        Link("Terms of Service", destination: URL(string: "https://datachainconsulting.com/terms")!)
                    }
                    .listRowBackground(Color(hex: "1A2B3C"))
                }
                .scrollContentBackground(.hidden)
                .foregroundStyle(.white)
            }
            .navigationTitle("Settings")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            openAIKey = KeychainService.shared.load(forKey: "openAIKey") ?? ""
        }
    }
}
