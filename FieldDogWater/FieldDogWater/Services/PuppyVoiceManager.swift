//
//  PuppyVoiceManager.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/11/03.
//

import Foundation
import AVFoundation
import SwiftUI
import Combine

/// Pre-defined voice lines for Da Huang (大黃) offline voice companion
public enum PuppyVoiceLine: CaseIterable {
    case reminderToDrink       // 主人，喝水囉！
    case woofGreatJob          // 汪汪！今天很棒！
    case drankWaterAgain       // 嘿嘿，又喝水了！
    case goalAlmostDone        // 今天的目標快完成了！
    case goodNightTomorrow     // 晚安，明天也要記得喝水喔！
    case spoiledNuzzle         // 撒嬌汪汪（頭部撫摸）
    case cuteBark              // 可愛動作（身體互動）
    
    public func text(isEnglish: Bool) -> String {
        switch self {
        case .reminderToDrink:
            return isEnglish ? "Master, time to drink water!" : "主人，喝水囉！"
        case .woofGreatJob:
            return isEnglish ? "Woof! You are doing great today!" : "汪汪！今天很棒！"
        case .drankWaterAgain:
            return isEnglish ? "Hehe, drank water again!" : "嘿嘿，又喝水了！"
        case .goalAlmostDone:
            return isEnglish ? "Today's goal is almost completed!" : "今天的目標快完成了！"
        case .goodNightTomorrow:
            return isEnglish ? "Good night! Remember to drink water tomorrow too!" : "晚安，明天也要記得喝水喔！"
        case .spoiledNuzzle:
            return isEnglish ? "Woof woof! I love you, master!" : "汪汪～最喜歡主人了！"
        case .cuteBark:
            return isEnglish ? "Arf! Let's stay hydrated!" : "汪！一起多喝好水！"
        }
    }
}

/// Offline voice companion service powered by native AVSpeechSynthesizer.
/// 100% offline, ambient audio session (mix with other apps, zero interference with music).
@MainActor
public final class PuppyVoiceManager: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    public static let shared = PuppyVoiceManager()
    
    public static let voiceEnabledKey = "puppy_voice_companion_enabled"
    
    @Published public var isVoiceEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isVoiceEnabled, forKey: Self.voiceEnabledKey)
            if !isVoiceEnabled && isSpeaking {
                stopSpeaking()
            }
        }
    }
    
    @Published public private(set) var isSpeaking: Bool = false
    
    private let synthesizer = AVSpeechSynthesizer()
    private var lastSpokenTimestamp: TimeInterval = 0.0
    private let minimumDebounceInterval: TimeInterval = 3.0 // At least 3 seconds between speech
    
    public override init() {
        // Defaults to true if never set
        if UserDefaults.standard.object(forKey: Self.voiceEnabledKey) == nil {
            self.isVoiceEnabled = true
            UserDefaults.standard.set(true, forKey: Self.voiceEnabledKey)
        } else {
            self.isVoiceEnabled = UserDefaults.standard.bool(forKey: Self.voiceEnabledKey)
        }
        
        super.init()
        synthesizer.delegate = self
        setupAudioSession()
        observeAudioInterruptions()
    }
    
    // MARK: - Audio Session Configuration
    
    private func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            // .ambient mode allows mixing with background music/podcasts without interruption
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            print("[PuppyVoiceManager] Failed to configure AVAudioSession: \(error)")
        }
    }
    
    private func observeAudioInterruptions() {
        NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let userInfo = notification.userInfo,
                  let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
                return
            }
            
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                switch type {
                case .began:
                    self.stopSpeaking()
                case .ended:
                    self.setupAudioSession()
                @unknown default:
                    break
                }
            }
        }
    }
    
    // MARK: - Public Speech Trigger
    
    @discardableResult
    public func speak(_ line: PuppyVoiceLine, force: Bool = false) -> Bool {
        guard isVoiceEnabled else { return false }
        
        let now = Date().timeIntervalSince1970
        if !force && (now - lastSpokenTimestamp < minimumDebounceInterval || isSpeaking) {
            return false // Debounced to avoid rapid repeated triggers
        }
        
        let text = line.text(isEnglish: LocaleHelper.isEnglish)
        return speakText(text)
    }
    
    @discardableResult
    public func speakCustom(_ text: String, force: Bool = false) -> Bool {
        guard isVoiceEnabled, !text.isEmpty else { return false }
        
        let now = Date().timeIntervalSince1970
        if !force && (now - lastSpokenTimestamp < minimumDebounceInterval || isSpeaking) {
            return false
        }
        
        return speakText(text)
    }
    
    public func stopSpeaking() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }
    
    // MARK: - Internal Synthesis
    
    private func speakText(_ text: String) -> Bool {
        setupAudioSession()
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = DogVoiceManager.shared.speechRate
        utterance.pitchMultiplier = DogVoiceManager.shared.pitchMultiplier
        utterance.volume = DogVoiceManager.shared.voiceVolume
        utterance.postUtteranceDelay = DogVoiceManager.shared.postUtteranceDelay
        utterance.voice = DogVoiceManager.shared.currentResolvedVoiceInfo.voice ?? DogVoiceManager.selectBestVoice(isEnglish: LocaleHelper.isEnglish)
        
        lastSpokenTimestamp = Date().timeIntervalSince1970
        isSpeaking = true
        synthesizer.speak(utterance)
        return true
    }
    
    // MARK: - AVSpeechSynthesizerDelegate
    
    nonisolated public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
        }
    }
    
    nonisolated public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
        }
    }
}
