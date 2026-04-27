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
    @State private var showMicDeniedAlert = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0D1B2A").ignoresSafeArea()
                VStack(spacing: 0) {
                    ZStack(alignment: .topLeading) {
                        TextEditor(text: $vm.content)
                            .font(.system(.body, design: .rounded))
                            .foregroundStyle(.white)
                            .scrollContentBackground(.hidden)
                            .background(Color.clear)
                            .padding()
                        if vm.content.isEmpty {
                            Text("Describe your dream in as much detail as you remember...")
                                .font(.system(.body, design: .rounded))
                                .foregroundStyle(.white.opacity(0.3))
                                .padding(20)
                                .allowsHitTesting(false)
                        }
                    }

                    // Live transcription preview
                    if speechService.isRecording && !speechService.transcript.isEmpty {
                        Text(speechService.transcript)
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.yellow.opacity(0.8))
                            .padding(.horizontal)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    // Mic permission error
                    if let micError = speechService.error {
                        Text(micError)
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.red.opacity(0.9))
                            .padding(.horizontal)
                            .frame(maxWidth: .infinity, alignment: .leading)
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
                                if !speechService.transcript.isEmpty {
                                    vm.content += (vm.content.isEmpty ? "" : " ") + speechService.transcript
                                }
                            } else {
                                speechService.startRecording()
                                if speechService.permissionDenied {
                                    showMicDeniedAlert = true
                                }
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

                    if let error = vm.error {
                        Text(error)
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.red.opacity(0.9))
                            .padding(.horizontal)
                            .multilineTextAlignment(.center)
                    }

                    Button(action: {
                        Task { await vm.interpretDream() }
                    }) {
                        HStack {
                            if vm.isInterpreting { ProgressView().tint(.black) }
                            else { Image(systemName: "sparkles") }
                            Text(vm.isInterpreting ? "Interpreting..." : "Interpret My Dream")
                                .font(.system(.headline, design: .rounded))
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
        .alert("Microphone Access Required", isPresented: $showMicDeniedAlert) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Please enable microphone access in Settings to record your dream by voice.")
        }
        .onChange(of: speechService.permissionDenied) { _, denied in
            if denied { showMicDeniedAlert = true }
        }
    }
}
