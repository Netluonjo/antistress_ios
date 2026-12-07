import Foundation
import AVFoundation
import AudioToolbox
import UIKit
import SwiftUI

final class AudioHapticEngine: ObservableObject {
    static let shared = AudioHapticEngine()

    @AppStorage("sound_enabled") var isSoundEnabled: Bool = true
    @AppStorage("haptics_enabled") var isHapticsEnabled: Bool = true

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let format: AVAudioFormat
    private var engineRunning = false

    private init() {
        format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
        setupEngine()
    }

    private func setupEngine() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            engine.attach(player)
            engine.connect(player, to: engine.mainMixerNode, format: format)
            try engine.start()
            player.play()
            engineRunning = true
        } catch {
            engineRunning = false
        }
    }

    private func ensureEngineRunning() {
        if !engineRunning {
            try? engine.start()
            player.play()
            engineRunning = engine.isRunning
        }
    }

    // Procedural sound buffer generator
    func playTone(frequency: Double, duration: Double = 0.25, decay: Double = 8.0, volume: Float = 0.35, noiseMix: Double = 0.0) {
        guard isSoundEnabled else { return }
        ensureEngineRunning()
        guard engineRunning else {
            AudioServicesPlaySystemSound(1104)
            return
        }

        let sampleRate = format.sampleRate
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }
        buffer.frameLength = frameCount
        guard let channel = buffer.floatChannelData?[0] else { return }

        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            let env = exp(-t * decay)
            let sine = sin(2.0 * .pi * frequency * t)
            let harmonic = 0.25 * sin(4.0 * .pi * frequency * t)
            let noise = noiseMix > 0 ? Double.random(in: -1...1) * noiseMix : 0
            channel[i] = Float((sine + harmonic + noise) * env) * volume
        }

        player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
    }

    func playBubblePop() {
        haptic(.medium)
        playTone(frequency: Double.random(in: 520...780), duration: 0.08, decay: 38.0, volume: 0.45, noiseMix: 0.35)
    }

    func playPopIt(pushed: Bool) {
        haptic(pushed ? .rigid : .soft)
        playTone(frequency: pushed ? 420 : 620, duration: 0.09, decay: 32.0, volume: 0.42, noiseMix: 0.15)
    }

    func playSwitchClick(isOn: Bool) {
        haptic(.heavy)
        playTone(frequency: isOn ? 1100 : 820, duration: 0.05, decay: 55.0, volume: 0.4, noiseMix: 0.4)
    }

    func playSlimeSquish(pitch: Double = 1.0) {
        haptic(.soft)
        let baseFreq = Double.random(in: 180...280) * max(0.7, min(1.5, pitch))
        playTone(frequency: baseFreq, duration: 0.12, decay: 18.0, volume: 0.25, noiseMix: 0.2)
    }

    func playCradleClack(intensity: Float = 1.0) {
        haptic(.medium)
        let vol = max(0.15, min(1.0, intensity)) * 0.45
        playTone(frequency: 1850, duration: 0.08, decay: 45.0, volume: vol, noiseMix: 0.25)
    }

    func playPenClick(out: Bool) {
        haptic(.rigid)
        playTone(frequency: out ? 1450 : 980, duration: 0.045, decay: 60.0, volume: 0.42, noiseMix: 0.3)
    }

    func playXylophoneNote(_ index: Int) {
        haptic(.light)
        // C5, D5, E5, F5, G5, A5, B5, C6
        let freqs = [523.25, 587.33, 659.25, 698.46, 783.99, 880.00, 987.77, 1046.50]
        let f = freqs[max(0, min(freqs.count - 1, index))]
        playTone(frequency: f, duration: 0.55, decay: 5.5, volume: 0.42)
    }

    func playBambooChime(_ index: Int) {
        haptic(.light)
        let freqs = [392.0, 440.0, 523.25, 587.33, 659.25, 783.99]
        let f = freqs[index % freqs.count]
        playTone(frequency: f, duration: 0.45, decay: 7.5, volume: 0.32, noiseMix: 0.08)
    }

    func playWaterDrop() {
        haptic(.soft)
        playTone(frequency: Double.random(in: 620...860), duration: 0.18, decay: 16.0, volume: 0.28)
    }

    func playWoodChop() {
        haptic(.heavy)
        playTone(frequency: 190, duration: 0.14, decay: 24.0, volume: 0.55, noiseMix: 0.65)
    }

    func playSparkle() {
        haptic(.light)
        playTone(frequency: 1318.5, duration: 0.28, decay: 10.0, volume: 0.28)
    }

    func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        guard isHapticsEnabled else { return }
        let gen = UIImpactFeedbackGenerator(style: style)
        gen.prepare()
        gen.impactOccurred()
    }
}
