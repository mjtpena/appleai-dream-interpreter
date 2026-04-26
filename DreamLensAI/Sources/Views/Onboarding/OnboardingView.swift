import SwiftUI

struct OnboardingView: View {
    @StateObject private var vm = OnboardingViewModel()
    @State private var showPaywall = false

    var body: some View {
        ZStack {
            StarfieldBackground()
            TabView(selection: $vm.step) {
                WelcomeStepView(step: $vm.step).tag(0)
                PurposeStepView(vm: vm).tag(1)
                NameStepView(vm: vm, showPaywall: $showPaywall).tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: vm.step)
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
        .preferredColorScheme(.dark)
    }
}

struct WelcomeStepView: View {
    @Binding var step: Int
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            Image(systemName: "moon.stars.fill")
                .font(.system(size: 80))
                .foregroundStyle(.yellow)
                .shadow(color: .yellow.opacity(0.5), radius: 20)
            Text("What does your dream mean?")
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
            Text("Discover what your subconscious is telling you")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
            Spacer()
            Button("Explore Your Dreams") { withAnimation { step = 1 } }
                .buttonStyle(GoldButtonStyle())
                .padding(.horizontal, 32)
        }
        .padding()
    }
}

struct PurposeStepView: View {
    @ObservedObject var vm: OnboardingViewModel
    var body: some View {
        VStack(spacing: 24) {
            Text("What brings you here?")
                .font(.title.bold()).foregroundStyle(.white)
                .padding(.top, 80)
            ForEach(vm.purposes, id: \.self) { purpose in
                Button(action: { vm.purpose = purpose; withAnimation { vm.step = 2 } }) {
                    Text(purpose)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(vm.purpose == purpose ? Color.yellow.opacity(0.3) : Color.white.opacity(0.1))
                        .cornerRadius(12)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(vm.purpose == purpose ? Color.yellow : Color.clear, lineWidth: 1))
                        .foregroundStyle(.white)
                }
            }
            Spacer()
        }
        .padding()
    }
}

struct NameStepView: View {
    @ObservedObject var vm: OnboardingViewModel
    @Binding var showPaywall: Bool
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Text("What should we call you?")
                .font(.title.bold()).foregroundStyle(.white)
            TextField("Your name", text: $vm.name)
                .textFieldStyle(.plain)
                .font(.title2)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .padding()
                .background(Color.white.opacity(0.1))
                .cornerRadius(12)
                .focused($focused)
            Text("Your AI guide will personalize your interpretations")
                .font(.subheadline).foregroundStyle(.white.opacity(0.6))
            Spacer()
            Button("Continue") {
                vm.completeOnboarding()
                showPaywall = true
            }
            .buttonStyle(GoldButtonStyle())
            .padding(.horizontal, 32)
            .disabled(vm.name.isEmpty)
        }
        .padding()
        .onAppear { focused = true }
    }
}
