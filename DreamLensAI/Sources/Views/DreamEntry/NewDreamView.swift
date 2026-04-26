import SwiftUI

struct NewDreamView: View {
    @Environment(\.managedObjectContext) private var ctx
    @Environment(\.dismiss) private var dismiss
    @StateObject private var speechService = SpeechService()
    @State private var vm: DreamEntryViewModel?
    @State private var showPaywall = false
    @EnvironmentObject private var subscriptionService: SubscriptionService

    var body: some View {
        Group {
            if let vm {
                NewDreamContent(vm: vm, speechService: speechService, showPaywall: $showPaywall)
            } else {
                ProgressView()
            }
        }
        .onAppear {
            vm = DreamEntryViewModel(context: ctx)
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
        .preferredColorScheme(.dark)
    }
}

struct NewDreamContent: View {
    @ObservedObject var vm: DreamEntryViewModel
    @ObservedObject var speechService: SpeechService
    @Binding var showPaywall: Bool
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var subscriptionService: SubscriptionService

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0D1B2A").ignoresSafeArea()
                VStack(spacing: 0) {
                    ZStack(alignment: .topLeading) {
                        TextEditor(text: $vm.content)
                            .font(.body)
                            .foregroundStyle(.white)
                            .scrollContentBackground(.hidden)
                            .background(Color.clear)
                            .padding()
                        if vm.content.isEmpty {
                            Text("Describe your dream in as much detail as you remember...")
                                .foregroundStyle(.white.opacity(0.3))
                                .padding(20)
                                .allowsHitTesting(false)
                        }
                    }

                    Divider().background(.white.opacity(0.2))

                    HStack(spacing: 16) {
                        ForEach(DreamEmotion.allCases, id: \.self) { emotion in
                            Button(action: { vm.emotion = emotion }) {
                                Text(emotion.emoji).font(.title2)
                                    .padding(8)
                                    .background(vm.emotion == emotion ? Color.yellow.opacity(0.3) : Color.clear)
                                    .cornerRadius(8)
                            }
                        }
                        Spacer()
                        Button(action: {
                            if speechService.isRecording {
                                speechService.stopRecording()
                                vm.content += speechService.transcript
                            } else {
                                speechService.startRecording()
                            }
                        }) {
                            Image(systemName: speechService.isRecording ? "stop.circle.fill" : "mic.fill")
                                .font(.title2)
                                .foregroundStyle(speechService.isRecording ? .red : .yellow)
                        }
                        Toggle("", isOn: $vm.isLucid)
                            .toggleStyle(SwitchToggleStyle(tint: .yellow))
                            .labelsHidden()
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 12)

                    if let interp = vm.interpretation {
                        InterpretationResultView(result: interp)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }

                    Button(action: {
                        Task { await vm.interpretDream() }
                    }) {
                        HStack {
                            if vm.isInterpreting { ProgressView().tint(.black) }
                            else { Image(systemName: "sparkles") }
                            Text(vm.isInterpreting ? "Interpreting..." : "Interpret My Dream")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(vm.canInterpret ? Color.yellow : Color.yellow.opacity(0.4))
                        .foregroundStyle(.black)
                        .cornerRadius(14)
                    }
                    .disabled(!vm.canInterpret || vm.isInterpreting)
                    .padding()
                }
            }
            .navigationTitle("New Dream")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.white)
                }
            }
        }
    }
}
