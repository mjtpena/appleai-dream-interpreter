import Foundation
import Speech
import AVFoundation

@MainActor
class SpeechService: ObservableObject {
    @Published var isRecording = false
    @Published var transcript = ""
    @Published var error: String?
    @Published var permissionDenied = false

    private var recognizer: SFSpeechRecognizer?
    private var audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?

    init() {
        recognizer = SFSpeechRecognizer(locale: .current)
    }

    func requestPermission() async -> Bool {
        let status = await withCheckedContinuation { cont in
            SFSpeechRecognizer.requestAuthorization { cont.resume(returning: $0) }
        }
        return status == .authorized
    }

    func startRecording() {
        guard !isRecording else { return }
        error = nil
        permissionDenied = false

        // Check microphone permission (iOS 17+)
        let micPermission = AVAudioApplication.shared.recordPermission
        guard micPermission == .granted else {
            if micPermission == .denied {
                permissionDenied = true
                error = "Microphone access is denied. Please enable it in Settings > Privacy > Microphone."
            } else {
                // Not determined — request it
                AVAudioApplication.requestRecordPermission { [weak self] granted in
                    Task { @MainActor [weak self] in
                        if granted {
                            self?.startRecording()
                        } else {
                            self?.permissionDenied = true
                            self?.error = "Microphone access is required to record dreams by voice."
                        }
                    }
                }
            }
            return
        }

        // Check speech recognition authorization
        guard SFSpeechRecognizer.authorizationStatus() == .authorized else {
            Task {
                let granted = await requestPermission()
                if granted { startRecording() }
                else {
                    permissionDenied = true
                    error = "Speech recognition is required to transcribe your dream."
                }
            }
            return
        }

        transcript = ""
        request = SFSpeechAudioBufferRecognitionRequest()
        guard let request else { return }
        request.shouldReportPartialResults = true

        let node = audioEngine.inputNode
        node.installTap(onBus: 0, bufferSize: 1024, format: node.outputFormat(forBus: 0)) { buf, _ in
            request.append(buf)
        }
        audioEngine.prepare()
        do {
            try audioEngine.start()
        } catch {
            self.error = "Could not start audio engine: \(error.localizedDescription)"
            return
        }
        isRecording = true

        task = recognizer?.recognitionTask(with: request) { [weak self] result, error in
            Task { @MainActor [weak self] in
                if let result { self?.transcript = result.bestTranscription.formattedString }
                if error != nil || result?.isFinal == true { self?.stopRecording() }
            }
        }
    }

    func stopRecording() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        task?.cancel()
        isRecording = false
    }
}
