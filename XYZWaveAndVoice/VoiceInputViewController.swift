import UIKit
import AVFoundation
import Speech
import XYZWaveAndVoice

private final class WaveDisplayTarget: NSObject {
    weak var owner: VoiceInputViewController?
    @objc func tick() { owner?.animateWave() }
}

class VoiceInputViewController: UIViewController {
    @IBOutlet weak var waveformView: XYZWaveformView!
    @IBOutlet weak var transcribedTextView: UITextView!
    private let engine = AVAudioEngine()
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en_US"))
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var displayLink: CADisplayLink?
    private let displayTarget = WaveDisplayTarget()
    private var tapInstalled = false
    private var audioLevel: CGFloat = 0
    private var starting = false
    private var session = UUID()
    private let statusLabel = UILabel()
    private let recordButton = UIButton(type: .system)
    private let card = UIView()

    override func viewDidLoad() {
        super.viewDidLoad()
        configureInterface()
    }

    private func configureInterface() {
        // Replace the storyboard's fixed frames with a responsive layout.
        view.subviews.forEach { $0.removeFromSuperview() }
        view.backgroundColor = UIColor(red: 0.025, green: 0.035, blue: 0.065, alpha: 1)
        let eyebrow = label("XYZ / VOICE STUDIO", size: 11, weight: .semibold, color: .systemCyan)
        let title = label("Give your voice\nroom to move.", size: 38, weight: .bold, color: .white)
        title.numberOfLines = 0
        title.adjustsFontSizeToFitWidth = true
        let subtitle = label("A little sound. A whole new dimension.", size: 14, weight: .regular, color: .lightGray)
        subtitle.numberOfLines = 0
        let header = UIStackView(arrangedSubviews: [eyebrow, title, subtitle])
        header.axis = .vertical
        header.spacing = 14
        card.backgroundColor = UIColor(white: 1, alpha: 0.035)
        card.layer.cornerRadius = 28
        card.layer.borderWidth = 1
        card.layer.borderColor = UIColor(white: 1, alpha: 0.09).cgColor
        let wave = XYZWaveformView()
        wave.backgroundColor = .clear
        waveformView = wave
        card.addSubview(wave)
        statusLabel.text = "READY WHEN YOU ARE"
        statusLabel.font = .monospacedSystemFont(ofSize: 10, weight: .medium)
        statusLabel.textColor = .systemCyan
        statusLabel.textAlignment = .center
        card.addSubview(statusLabel)
        let transcript = UITextView()
        transcript.backgroundColor = .clear
        transcript.textColor = UIColor(white: 0.85, alpha: 1)
        transcript.font = .systemFont(ofSize: 20, weight: .medium)
        transcript.isEditable = false
        transcript.text = "Your words will appear here."
        transcript.accessibilityLabel = "Live transcript"
        transcribedTextView = transcript
        let caption = label("LIVE TRANSCRIPT", size: 10, weight: .semibold, color: .gray)
        var configuration = UIButton.Configuration.filled()
        configuration.title = "Start listening"
        configuration.image = UIImage(systemName: "mic.fill")
        configuration.imagePadding = 10
        configuration.baseBackgroundColor = .systemCyan
        configuration.baseForegroundColor = UIColor(white: 0.05, alpha: 1)
        configuration.cornerStyle = .capsule
        recordButton.configuration = configuration
        recordButton.addTarget(self, action: #selector(toggleRecording), for: .touchUpInside)
        let footnote = label("POWERED BY APPLE SPEECH", size: 9, weight: .medium, color: .gray)
        footnote.textAlignment = .center
        let stack = UIStackView(arrangedSubviews: [header, card, caption, transcript, recordButton, footnote])
        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        wave.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: guide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 28),
            stack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -28),
            stack.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -16),
            card.heightAnchor.constraint(equalTo: guide.heightAnchor, multiplier: 0.30),
            wave.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
            wave.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
            wave.topAnchor.constraint(equalTo: card.topAnchor, constant: 10),
            wave.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -32),
            statusLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20),
            statusLabel.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            recordButton.heightAnchor.constraint(equalToConstant: 56)
        ])
    }

    private func label(_ text: String, size: CGFloat, weight: UIFont.Weight, color: UIColor) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: size, weight: weight)
        label.textColor = color
        return label
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        displayTarget.owner = self
        let link = CADisplayLink(target: displayTarget, selector: #selector(WaveDisplayTarget.tick))
        link.preferredFramesPerSecond = UIAccessibility.isReduceMotionEnabled ? 15 : 60
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        displayLink?.invalidate()
        displayLink = nil
        stopRecording()
    }

    fileprivate func animateWave() {
        waveformView.phaseShift = UIAccessibility.isReduceMotionEnabled ? 0 : -0.055
        waveformView.updateWithLevel(audioLevel)
    }

    @objc private func toggleRecording() {
        if engine.isRunning || starting { stopRecording() } else { startRecording() }
    }

    @IBAction func startButtonTapped(_ sender: UIButton) { startRecording() }
    @IBAction func stopButtonTapped(_ sender: UIButton) { stopRecording() }

    func startRecording() {
        guard !starting, !engine.isRunning else { return }
        starting = true
        let token = UUID()
        session = token
        statusLabel.text = "REQUESTING PERMISSION"
        SFSpeechRecognizer.requestAuthorization { [weak self] speech in
            AVAudioSession.sharedInstance().requestRecordPermission { microphone in
                DispatchQueue.main.async {
                    guard let self = self, self.session == token, self.view.window != nil else { return }
                    guard speech == .authorized, microphone else {
                        self.stopRecording()
                        self.statusLabel.text = "MICROPHONE & SPEECH ACCESS REQUIRED"
                        return
                    }
                    self.beginRecording(token: token)
                }
            }
        }
    }

    private func beginRecording(token: UUID) {
        guard let recognizer = recognizer, recognizer.isAvailable else {
            stopRecording()
            statusLabel.text = "SPEECH RECOGNITION UNAVAILABLE"
            return
        }
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true)
            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            guard format.sampleRate > 0, format.channelCount > 0 else {
                stopRecording()
                statusLabel.text = "NO AUDIO INPUT AVAILABLE"
                return
            }
            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true
            self.request = request
            task = recognizer.recognitionTask(with: request) { [weak self] result, error in
                DispatchQueue.main.async {
                    guard let self = self, self.session == token else { return }
                    if let result = result { self.transcribedTextView.text = result.bestTranscription.formattedString }
                    if error != nil || result?.isFinal == true {
                        self.stopRecording()
                        if error != nil { self.statusLabel.text = "SESSION ENDED · TAP TO RETRY" }
                    }
                }
            }
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
                request.append(buffer)
                guard let channel = buffer.floatChannelData?[0], buffer.frameLength > 0 else { return }
                var sum: Float = 0
                for index in 0..<Int(buffer.frameLength) { sum += channel[index] * channel[index] }
                let rms = sqrt(sum / Float(buffer.frameLength))
                DispatchQueue.main.async {
                    guard let self = self, self.session == token else { return }
                    self.audioLevel = CGFloat(min(1, rms * 5))
                }
            }
            tapInstalled = true
            engine.prepare()
            try engine.start()
            starting = false
            transcribedTextView.text = "Listening to you…"
            statusLabel.text = "● LIVE · LISTENING"
            recordButton.configuration?.title = "Finish listening"
            recordButton.configuration?.image = UIImage(systemName: "stop.fill")
        } catch {
            stopRecording()
            statusLabel.text = "UNABLE TO START · TAP TO RETRY"
        }
    }

    func stopRecording() {
        session = UUID()
        starting = false
        engine.stop()
        if tapInstalled { engine.inputNode.removeTap(onBus: 0); tapInstalled = false }
        request?.endAudio()
        task?.cancel()
        task = nil
        request = nil
        audioLevel = 0
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        statusLabel.text = "READY WHEN YOU ARE"
        recordButton.configuration?.title = "Start listening"
        recordButton.configuration?.image = UIImage(systemName: "mic.fill")
    }

    deinit { displayLink?.invalidate() }
}
