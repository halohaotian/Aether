import AVFoundation
import UIKit

/// 合成音效管理器 - 全部用代码生成,无音频文件依赖
/// 设计要点:
///   - AVAudioEngine 必须在主线程初始化,延迟到首次使用
///   - 模拟器无音频输出,我们用 try-catch 兜底,失败时静默
///   - 所有调度都跳到主线程
final class AudioManager {
    static let shared = AudioManager()

    private var audioEngine: AVAudioEngine?
    private var isEngineRunning = true
    private let engineQueue = DispatchQueue(label: "aether.audio.engine", qos: .userInitiated)
    private var isSetup = false

    private init() {}

    var isEnabled: Bool {
        get { isEngineRunning }
        set { isEngineRunning = newValue }
    }

    /// 懒初始化音频引擎 - 必须在主线程调用
    private func setupEngineIfNeeded() {
        guard !isSetup else { return }
        isSetup = true
        DispatchQueue.main.async { [weak self] in
            self?.createEngineOnMain()
        }
    }

    private func createEngineOnMain() {
        // 模拟器无音频硬件 - 静默跳过
        #if targetEnvironment(simulator)
        return
        #else
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            return
        }
        let engine = AVAudioEngine()
        do {
            try engine.start()
            audioEngine = engine
        } catch {
            audioEngine = nil
        }
        #endif
    }

    func playMatch(combo: Int) {
        setupEngineIfNeeded()
        let frequency = 400.0 + Double(min(combo * 20, 400))
        playTone(frequency: frequency, duration: 0.12, volume: 0.15)
    }

    func playMismatch() {
        setupEngineIfNeeded()
        playTone(frequency: 110, duration: 0.2, volume: 0.2)
    }

    func playGold() {
        setupEngineIfNeeded()
        playTone(frequency: 880, duration: 0.15, volume: 0.15)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            self?.playTone(frequency: 1320, duration: 0.15, volume: 0.12)
        }
    }

    func playComboMilestone() {
        setupEngineIfNeeded()
        let notes = [523, 659, 784, 1047]
        for (i, note) in notes.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.06) { [weak self] in
                self?.playTone(frequency: Double(note), duration: 0.15, volume: 0.12)
            }
        }
    }

    func playGameOver() {
        setupEngineIfNeeded()
        let notes = [400, 350, 300, 200]
        for (i, note) in notes.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.12) { [weak self] in
                self?.playTone(frequency: Double(note), duration: 0.2, volume: 0.15)
            }
        }
    }

    func playButtonTap() {
        setupEngineIfNeeded()
        playTone(frequency: 600, duration: 0.05, volume: 0.08)
    }

    private func playTone(frequency: Double, duration: Double, volume: Float) {
        guard isEngineRunning else { return }
        #if targetEnvironment(simulator)
        // 模拟器上无音频输出,直接返回,不影响其他逻辑
        return
        #else
        guard let engine = audioEngine else { return }
        let format = engine.outputNode.outputFormat(forBus: 0)
        let sampleRate = format.sampleRate
        let totalSamples = AVAudioFrameCount(sampleRate * duration)

        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: totalSamples) else { return }
        buffer.frameLength = totalSamples

        let channels = Int(format.channelCount)
        for ch in 0..<channels {
            let channelData = buffer.floatChannelData![ch]
            for i in 0..<Int(totalSamples) {
                let t = Double(i) / sampleRate
                let envelope = min(1.0, t * 40) * min(1.0, (duration - t) * 10)
                let sample = sin(2.0 * .pi * frequency * t)
                channelData[i] = Float(sample * envelope) * volume
            }
        }

        let player = AVAudioPlayerNode()
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        player.play()
        player.scheduleBuffer(buffer, completionHandler: { [weak player] in
            DispatchQueue.main.async {
                player?.stop()
                if let p = player {
                    engine.detach(p)
                }
            }
        })
        #endif
    }
}

/// 触觉反馈
enum HapticManager {
    static var enabled = true

    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        guard enabled else { return }
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }

    static func notify(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        guard enabled else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }
}
