import AVFoundation

final class SoundService {
    static let shared = SoundService()

    private let engine = AVAudioEngine()
    private var players: [AVAudioPlayerNode] = []
    private var playerCursor = 0
    private let sampleRate: Double = 44100
    private let poolSize = 8

    private init() {
        setupSession()
        setupPool()
    }

    private func setupSession() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: .mixWithOthers)
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    private func setupPool() {
        players = (0..<poolSize).map { _ in AVAudioPlayerNode() }
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        for p in players {
            engine.attach(p)
            engine.connect(p, to: engine.mainMixerNode, format: format)
        }
        try? engine.start()

        NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: nil, queue: .main
        ) { [weak self] _ in
            try? self?.engine.start()
        }
    }

    private var isEnabled: Bool {
        UserDefaults.standard.object(forKey: "soundEnabled") == nil
            ? true
            : UserDefaults.standard.bool(forKey: "soundEnabled")
    }

    // MARK: - Tone generation

    private func buffer(frequency: Float, duration: Double,
                        volume: Float, decay: Float = 4.0) -> AVAudioPCMBuffer? {
        let frames = AVAudioFrameCount(sampleRate * duration)
        guard let fmt = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buf = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: frames),
              let ch = buf.floatChannelData?[0] else { return nil }
        buf.frameLength = frames
        let fade = Int(sampleRate * 0.010)
        for i in 0..<Int(frames) {
            let t = Float(i) / Float(sampleRate)
            let env = exp(-t * decay)
            var s = sinf(2 * .pi * frequency * t) * volume * env
            if i < fade { s *= Float(i) / Float(fade) }
            ch[i] = s
        }
        return buf
    }

    private func tone(_ freq: Float, _ dur: Double, vol: Float = 0.28,
                      decay: Float = 5.0, after: Double = 0) {
        guard isEnabled, engine.isRunning else { return }
        let work = {
            let idx = self.playerCursor % self.poolSize
            self.playerCursor += 1
            let p = self.players[idx]
            guard let buf = self.buffer(frequency: freq, duration: dur,
                                        volume: vol, decay: decay) else { return }
            p.stop()
            p.scheduleBuffer(buf)
            if !p.isPlaying { p.play() }
        }
        if after > 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + after, execute: work)
        } else {
            work()
        }
    }

    // MARK: - Game sound events

    /// Short whoosh when card flies out
    func playSwipe() {
        tone(800, 0.07, vol: 0.12, decay: 12)
    }

    /// Ascending ding for net-positive card outcome
    func playPositive() {
        tone(523, 0.18, vol: 0.22, decay: 6)
        tone(659, 0.20, vol: 0.22, decay: 5, after: 0.11)
    }

    /// Descending tone for net-negative card outcome
    func playNegative() {
        tone(349, 0.18, vol: 0.18, decay: 6)
        tone(262, 0.22, vol: 0.18, decay: 4, after: 0.11)
    }

    /// 4-note ascending fanfare when career stage unlocks
    func playStageUp() {
        let seq: [(Float, Double, Double)] = [
            (523, 0.18, 0.00),
            (659, 0.18, 0.13),
            (784, 0.18, 0.26),
            (1047, 0.30, 0.39),
        ]
        seq.forEach { tone($0, $1, vol: 0.26, decay: 4, after: $2) }
    }

    /// Sad descending phrase on game over
    func playGameOver() {
        let seq: [(Float, Double, Double)] = [
            (392, 0.22, 0.00),
            (349, 0.22, 0.16),
            (330, 0.22, 0.32),
            (294, 0.36, 0.48),
        ]
        seq.forEach { tone($0, $1, vol: 0.20, decay: 3, after: $2) }
    }

    /// Victory fanfare on win
    func playWin() {
        let seq: [(Float, Double, Double)] = [
            (523,  0.16, 0.00),
            (659,  0.16, 0.10),
            (784,  0.16, 0.20),
            (1047, 0.22, 0.30),
            (1319, 0.40, 0.50),
        ]
        seq.forEach { tone($0, $1, vol: 0.26, decay: 3.5, after: $2) }
    }

    /// Three ascending sparkle tones for golden card
    func playGoldenCard() {
        let seq: [(Float, Double, Double)] = [
            (1047, 0.09, 0.00),
            (1319, 0.09, 0.07),
            (1568, 0.14, 0.14),
        ]
        seq.forEach { tone($0, $1, vol: 0.18, decay: 8, after: $2) }
    }
}
