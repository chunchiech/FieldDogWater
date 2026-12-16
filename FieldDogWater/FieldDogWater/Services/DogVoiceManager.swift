//
//  DogVoiceManager.swift
//  FieldDogWater
//
//  Created by Antigravity on 2026/11/4.
//

import Foundation
import AVFoundation
import SwiftUI
import Combine

/// Detailed metadata describing the currently resolved speech synthesis voice.
public struct ResolvedVoiceInfo: Identifiable, Hashable, Equatable, Sendable {
    public var id: String { identifier }
    public let voice: AVSpeechSynthesisVoice?
    public let name: String
    public let identifier: String
    public let language: String
    public let qualityDescription: String
    public let isFemale: Bool
    public let fallbackNote: String?
    
    public init(
        voice: AVSpeechSynthesisVoice?,
        name: String,
        identifier: String,
        language: String,
        qualityDescription: String,
        isFemale: Bool,
        fallbackNote: String? = nil
    ) {
        self.voice = voice
        self.name = name
        self.identifier = identifier
        self.language = language
        self.qualityDescription = qualityDescription
        self.isFemale = isFemale
        self.fallbackNote = fallbackNote
    }
    
    public static func == (lhs: ResolvedVoiceInfo, rhs: ResolvedVoiceInfo) -> Bool {
        lhs.identifier == rhs.identifier
    }
    
    public func hash(into hasher: inout Hasher) {
        hasher.combine(identifier)
    }
}

/// Native Apple Speech Synthesizer companion voice engine for Da Huang (大黃).
/// 100% offline, free, native system voices with dynamic Taiwanese Mandarin sweet female voice selection,
/// priority preemption, ambient audio mixing, deduplication, and synchronized subtitles.
@MainActor
public final class DogVoiceManager: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    public static let shared = DogVoiceManager()
    
    // MARK: - Persistence Keys
    public static let voiceEnabledKey = "dog_voice_enabled"
    public static let voiceVolumeKey = "dog_voice_volume"
    public static let voiceRateKey = "dog_voice_rate"
    public static let voicePitchKey = "dog_voice_pitch"
    public static let preferFemaleVoiceKey = "dog_voice_prefer_female"
    public static let selectedVoiceIdentifierKey = "dog_voice_selected_identifier"
    
    // MARK: - Voice Engine Defaults
    public static let defaultSpeechRate: Float = 0.46
    public static let defaultPitchMultiplier: Float = 1.20
    public static let defaultVoiceVolume: Float = 0.90
    
    // MARK: - Published State
    
    /// User-selected voice identifier, or "auto" to automatically select the optimal voice.
    @Published public var selectedVoiceIdentifier: String {
        didSet {
            UserDefaults.standard.set(selectedVoiceIdentifier, forKey: Self.selectedVoiceIdentifierKey)
            refreshResolvedVoice()
        }
    }
    
    /// Global voice enable / mute switch.
    @Published public var isVoiceEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isVoiceEnabled, forKey: Self.voiceEnabledKey)
            if !isVoiceEnabled && isSpeaking {
                stopSpeaking()
            }
        }
    }
    
    /// Independent companion voice volume (0.0 to 1.0). Does NOT alter iPhone system hardware volume.
    /// Default: 0.90
    @Published public var voiceVolume: Float {
        didSet {
            let clamped = max(0.0, min(1.0, voiceVolume))
            if clamped != voiceVolume {
                voiceVolume = clamped
            }
            UserDefaults.standard.set(voiceVolume, forKey: Self.voiceVolumeKey)
        }
    }
    
    /// Whether to prioritize sweet female voices. Default: true
    @Published public var preferFemaleVoice: Bool {
        didSet {
            UserDefaults.standard.set(preferFemaleVoice, forKey: Self.preferFemaleVoiceKey)
            refreshResolvedVoice()
        }
    }
    
    /// Speech rate for companion dialogue pacing. Default: 0.46 (cute, natural cadence).
    @Published public var speechRate: Float {
        didSet {
            let clamped = max(0.20, min(0.80, speechRate))
            if clamped != speechRate {
                speechRate = clamped
            }
            let mult = speechRate / 0.5
            if abs(speechRateMultiplier - mult) > 0.001 {
                speechRateMultiplier = mult
            }
            UserDefaults.standard.set(speechRate, forKey: Self.voiceRateKey)
        }
    }
    
    /// Backward-compatibility speech rate multiplier (0.46 / 0.5 = 0.92).
    @Published public var speechRateMultiplier: Float {
        didSet {
            let computed = speechRateMultiplier * 0.5
            if abs(speechRate - computed) > 0.001 {
                speechRate = computed
            }
        }
    }
    
    /// Pitch multiplier for Da Huang's sweet, natural youthful female tone.
    /// Default 1.20 provides a lively, cute voice without robotic high-pitched distortion.
    @Published public var pitchMultiplier: Float {
        didSet {
            let clamped = max(0.80, min(1.60, pitchMultiplier))
            if clamped != pitchMultiplier {
                pitchMultiplier = clamped
            }
            UserDefaults.standard.set(pitchMultiplier, forKey: Self.voicePitchKey)
        }
    }
    
    /// Post utterance delay (seconds) to create a relaxed, natural cadence. Default: 0.25
    @Published public var postUtteranceDelay: TimeInterval = 0.25
    
    /// Currently resolved voice metadata (name, quality, fallback status).
    @Published public private(set) var currentResolvedVoiceInfo: ResolvedVoiceInfo
    
    /// Current displayed subtitle text. Synchronized with speech start & auto-cleared on completion.
    @Published public private(set) var currentSubtitle: String? = nil
    
    /// Currently playing voice line metadata.
    @Published public private(set) var currentVoiceLine: BigYellowVoiceLine? = nil
    
    /// Whether speech synthesizer is actively speaking.
    @Published public private(set) var isSpeaking: Bool = false
    
    /// Compatibility flag for UI dialog bubble rendering.
    public var isUsingTTSFallback: Bool {
        false
    }
    
    // MARK: - Internal Engine & State
    
    private let synthesizer = AVSpeechSynthesizer()
    private var lastSpokenTimestamps: [String: TimeInterval] = [:]
    public var deduplicationInterval: TimeInterval = 4.0 // 4 seconds debounce per line
    
    private var activeCompletionCallback: (() -> Void)? = nil
    private var subtitleDismissTask: Task<Void, Never>? = nil
    
    // MARK: - Initialization
    
    public override init() {
        // Read persisted enabled state (defaults to true)
        if UserDefaults.standard.object(forKey: Self.voiceEnabledKey) == nil {
            self.isVoiceEnabled = true
            UserDefaults.standard.set(true, forKey: Self.voiceEnabledKey)
        } else {
            self.isVoiceEnabled = UserDefaults.standard.bool(forKey: Self.voiceEnabledKey)
        }
        
        // Read persisted volume (defaults to 0.90)
        if UserDefaults.standard.object(forKey: Self.voiceVolumeKey) == nil {
            self.voiceVolume = 0.90
            UserDefaults.standard.set(0.90, forKey: Self.voiceVolumeKey)
        } else {
            let savedVolume = UserDefaults.standard.float(forKey: Self.voiceVolumeKey)
            self.voiceVolume = max(0.0, min(1.0, savedVolume))
        }
        
        // Read persisted prefer female voice (defaults to true)
        let initialPreferFemale: Bool
        if UserDefaults.standard.object(forKey: Self.preferFemaleVoiceKey) == nil {
            initialPreferFemale = true
            UserDefaults.standard.set(true, forKey: Self.preferFemaleVoiceKey)
        } else {
            initialPreferFemale = UserDefaults.standard.bool(forKey: Self.preferFemaleVoiceKey)
        }
        self.preferFemaleVoice = initialPreferFemale
        
        // Read persisted speech rate (defaults to 0.46)
        if UserDefaults.standard.object(forKey: Self.voiceRateKey) == nil {
            self.speechRate = 0.46
            self.speechRateMultiplier = 0.92
            UserDefaults.standard.set(0.46, forKey: Self.voiceRateKey)
        } else {
            let savedRate = UserDefaults.standard.float(forKey: Self.voiceRateKey)
            let rate = savedRate > 0.0 ? savedRate : 0.46
            self.speechRate = rate
            self.speechRateMultiplier = rate / 0.5
        }
        
        // Read persisted pitch multiplier (defaults to 1.20)
        if UserDefaults.standard.object(forKey: Self.voicePitchKey) == nil {
            self.pitchMultiplier = 1.20
            UserDefaults.standard.set(1.20, forKey: Self.voicePitchKey)
        } else {
            let savedPitch = UserDefaults.standard.float(forKey: Self.voicePitchKey)
            self.pitchMultiplier = savedPitch > 0.0 ? savedPitch : 1.20
        }
        
        // Read persisted selected voice identifier (defaults to "auto")
        let initialSelectedVoiceId = UserDefaults.standard.string(forKey: Self.selectedVoiceIdentifierKey) ?? "auto"
        self.selectedVoiceIdentifier = initialSelectedVoiceId
        
        self.currentResolvedVoiceInfo = Self.resolveVoice(
            selectedIdentifier: initialSelectedVoiceId,
            preferFemale: initialPreferFemale,
            isEnglish: LocaleHelper.isEnglish
        )
        
        super.init()
        synthesizer.delegate = self
        setupAudioSession()
        observeAudioInterruptions()
    }
    
    // MARK: - Dynamic Taiwanese Female Voice Selection & Resolution
    
    /// Resets all voice engine settings to official defaults.
    public func resetToDefaults() {
        self.speechRate = Self.defaultSpeechRate
        self.pitchMultiplier = Self.defaultPitchMultiplier
        self.voiceVolume = Self.defaultVoiceVolume
        self.selectedVoiceIdentifier = "auto"
        self.preferFemaleVoice = true
        refreshResolvedVoice()
    }
    
    public func refreshResolvedVoice() {
        self.currentResolvedVoiceInfo = Self.resolveVoice(
            selectedIdentifier: selectedVoiceIdentifier,
            preferFemale: preferFemaleVoice,
            isEnglish: LocaleHelper.isEnglish
        )
    }
    
    /// Whether only Meijia is available on this device as a zh-TW female voice.
    public var isOnlyMeijiaAvailableOnDevice: Bool {
        Self.checkOnlyMeijiaAvailableOnDevice()
    }
    
    public static func checkOnlyMeijiaAvailableOnDevice() -> Bool {
        let allVoices = AVSpeechSynthesisVoice.speechVoices()
        let zhTWFemale = allVoices.filter { $0.language == "zh-TW" && ($0.gender == .female || isKnownFemaleVoice($0)) }
        return zhTWFemale.count <= 1 && zhTWFemale.allSatisfy { $0.identifier.contains("Meijia") || $0.name.contains("美佳") }
    }
    
    /// Dynamically searches `speechVoices()` for Apple native "Lanlan" (嵐嵐 / 岚岚).
    /// Strictly verifies actual existence without guessing or hardcoding.
    public static func findLanlanVoice() -> AVSpeechSynthesisVoice? {
        let allVoices = AVSpeechSynthesisVoice.speechVoices()
        
        // Priority A: Enhanced or Premium Lanlan
        if let highQuality = allVoices.first(where: { v in
            let nameMatch = v.name.contains("嵐") || v.name.contains("岚") || v.name.localizedCaseInsensitiveContains("lanlan")
            let idMatch = v.identifier.localizedCaseInsensitiveContains("lanlan")
            let isHighQuality = v.quality == .enhanced || v.quality == .premium
            return (nameMatch || idMatch) && isHighQuality
        }) {
            return highQuality
        }
        
        // Priority B: Any available Lanlan (e.g. compact/default)
        if let anyLanlan = allVoices.first(where: { v in
            let nameMatch = v.name.contains("嵐") || v.name.contains("岚") || v.name.localizedCaseInsensitiveContains("lanlan")
            let idMatch = v.identifier.localizedCaseInsensitiveContains("lanlan")
            return nameMatch || idMatch
        }) {
            return anyLanlan
        }
        
        return nil
    }
    
    /// Dynamically searches `speechVoices()` for Apple native "Meijia" (美佳) fallback voice.
    public static func findMeijiaVoice() -> AVSpeechSynthesisVoice? {
        let allVoices = AVSpeechSynthesisVoice.speechVoices()
        
        // Priority A: Enhanced or Premium Meijia
        if let highQuality = allVoices.first(where: { v in
            let isMeijia = v.name.contains("美佳") || v.name.localizedCaseInsensitiveContains("meijia") || v.identifier.localizedCaseInsensitiveContains("meijia")
            let isHighQuality = v.quality == .enhanced || v.quality == .premium
            return isMeijia && isHighQuality
        }) {
            return highQuality
        }
        
        // Priority B: Standard / Compact Meijia
        if let defaultMeijia = allVoices.first(where: { v in
            let isMeijia = v.name.contains("美佳") || v.name.localizedCaseInsensitiveContains("meijia") || v.identifier.localizedCaseInsensitiveContains("meijia")
            return isMeijia
        }) {
            return defaultMeijia
        }
        
        return AVSpeechSynthesisVoice(language: "zh-TW")
    }
    
    /// Returns whether the active companion voice is Apple's native "Lanlan" (嵐嵐).
    public var isUsingLanlan: Bool {
        let idLower = currentResolvedVoiceInfo.identifier.lowercased()
        let name = currentResolvedVoiceInfo.name
        return idLower.contains("lanlan") || name.contains("嵐") || name.contains("岚")
    }
    
    /// Returns whether the companion voice is operating on the "Meijia" (美佳) fallback.
    public var isUsingMeijiaFallback: Bool {
        let idLower = currentResolvedVoiceInfo.identifier.lowercased()
        let name = currentResolvedVoiceInfo.name
        return !isUsingLanlan && (idLower.contains("meijia") || name.contains("美佳"))
    }
    
    public static func qualityDisplayString(_ quality: AVSpeechSynthesisVoiceQuality) -> String {
        switch quality {
        case .premium:
            return LocaleHelper.isEnglish ? "Premium Quality" : "最佳音質 (Premium)"
        case .enhanced:
            return LocaleHelper.isEnglish ? "Enhanced Quality" : "進階音質 (Enhanced)"
        case .default:
            return LocaleHelper.isEnglish ? "Default Quality" : "標準音質 (Default)"
        @unknown default:
            return LocaleHelper.isEnglish ? "Standard Quality" : "標準音質"
        }
    }
    
    private static func isKnownFemaleVoice(_ voice: AVSpeechSynthesisVoice) -> Bool {
        if voice.gender == .female { return true }
        let idLower = voice.identifier.lowercased()
        let nameLower = voice.name.lowercased()
        let femaleKeywords = [
            "meijia", "mei-jia", "美佳",
            "lanlan", "lan-lan", "嵐嵐", "岚岚",
            "shufen", "淑芬",
            "tingting", "ting-ting", "婷婷",
            "sinji", "sin-ji", "善芝",
            "hiuga", "曉佳",
            "female", "siri_female"
        ]
        return femaleKeywords.contains { idLower.contains($0) || nameLower.contains($0) }
    }
    
    public static func resolveVoice(
        selectedIdentifier: String = "auto",
        preferFemale: Bool = true,
        isEnglish: Bool = false
    ) -> ResolvedVoiceInfo {
        let allVoices = AVSpeechSynthesisVoice.speechVoices()
        
        // 1. Explicit user selection overrides auto logic (unless set to "auto")
        if selectedIdentifier != "auto",
           let explicitVoice = allVoices.first(where: { $0.identifier == selectedIdentifier }) {
            let isFem = explicitVoice.gender == .female || isKnownFemaleVoice(explicitVoice)
            let qDesc = qualityDisplayString(explicitVoice.quality)
            return ResolvedVoiceInfo(
                voice: explicitVoice,
                name: explicitVoice.name,
                identifier: explicitVoice.identifier,
                language: explicitVoice.language,
                qualityDescription: qDesc,
                isFemale: isFem,
                fallbackNote: nil
            )
        }
        
        if isEnglish {
            let enVoices = allVoices.filter { $0.language.hasPrefix("en") }
            var chosen: AVSpeechSynthesisVoice? = nil
            if preferFemale {
                chosen = enVoices.first { ($0.gender == .female || isKnownFemaleVoice($0)) && ($0.quality == .premium || $0.quality == .enhanced) }
                    ?? enVoices.first { $0.gender == .female || isKnownFemaleVoice($0) }
            }
            if chosen == nil {
                chosen = enVoices.first { $0.quality == .premium || $0.quality == .enhanced }
                    ?? AVSpeechSynthesisVoice(language: "en-US")
            }
            
            let name = chosen?.name ?? "Samantha"
            let id = chosen?.identifier ?? "com.apple.speech.synthesis.voice.samantha"
            let isFem = chosen?.gender == .female || (chosen != nil && isKnownFemaleVoice(chosen!))
            let qDesc = qualityDisplayString(chosen?.quality ?? .default)
            return ResolvedVoiceInfo(
                voice: chosen,
                name: name,
                identifier: id,
                language: chosen?.language ?? "en-US",
                qualityDescription: qDesc,
                isFemale: isFem,
                fallbackNote: preferFemale && !isFem ? (LocaleHelper.isEnglish ? "No female voice found; using system standard" : "目前無可用女聲，已採用系統標準語音") : nil
            )
        } else {
            // Target: Chinese / Taiwanese companion voice (zh-TW target)
            // Priority 1: Primary voice - Apple 原生「嵐嵐」增強音質
            if let lanlan = findLanlanVoice() {
                return ResolvedVoiceInfo(
                    voice: lanlan,
                    name: lanlan.name,
                    identifier: lanlan.identifier,
                    language: lanlan.language,
                    qualityDescription: qualityDisplayString(lanlan.quality),
                    isFemale: true,
                    fallbackNote: nil
                )
            }
            
            // Priority 2: Fallback voice - 美佳 (Meijia) if 嵐嵐 is not downloaded or unavailable
            if let meijia = findMeijiaVoice() {
                return ResolvedVoiceInfo(
                    voice: meijia,
                    name: meijia.name,
                    identifier: meijia.identifier,
                    language: meijia.language,
                    qualityDescription: qualityDisplayString(meijia.quality),
                    isFemale: true,
                    fallbackNote: "首選聲線「嵐嵐（增強音質）」尚未下載或無法使用，已自動退回「美佳」"
                )
            }
            
            // Priority 3: System standard fallback
            let defaultTW = AVSpeechSynthesisVoice(language: "zh-TW")
            let isFem = defaultTW != nil && (defaultTW!.gender == .female || isKnownFemaleVoice(defaultTW!))
            return ResolvedVoiceInfo(
                voice: defaultTW,
                name: defaultTW?.name ?? "系統預設 (zh-TW)",
                identifier: defaultTW?.identifier ?? "default.zh-TW",
                language: "zh-TW",
                qualityDescription: qualityDisplayString(defaultTW?.quality ?? .default),
                isFemale: isFem,
                fallbackNote: "首選聲線「嵐嵐」尚未下載，已使用系統預設語音"
            )
        }
    }
    
    public static func selectBestVoice(isEnglish: Bool) -> AVSpeechSynthesisVoice? {
        resolveVoice(preferFemale: true, isEnglish: isEnglish).voice
    }
    
    // MARK: - Audio Session (Ambient, Mix with Others)
    
    /// Configures audio session to `.ambient` with `.mixWithOthers`.
    /// Never interrupts background music or Podcasts.
    private func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            print("[DogVoiceManager] Failed to set AVAudioSession: \(error)")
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
    
    // MARK: - Core Playback API
    
    /// Requests to speak a specific `BigYellowVoiceLine`.
    /// - Parameters:
    ///   - line: The voice line to speak.
    ///   - force: If true, bypasses deduplication checks.
    ///   - completion: Callback executed when speech cleanly finishes.
    /// - Returns: `true` if playback started or successfully preempted, `false` if rejected.
    @discardableResult
    public func play(
        _ line: BigYellowVoiceLine,
        force: Bool = false,
        completion: (() -> Void)? = nil
    ) -> Bool {
        guard isVoiceEnabled else {
            return false
        }
        
        let now = Date().timeIntervalSince1970
        
        // 1. Deduplication check: Short-time identical line suppression
        if !force {
            if let lastTime = lastSpokenTimestamps[line.id], (now - lastTime) < deduplicationInterval {
                return false
            }
        }
        
        // 2. Priority Preemption Rule:
        // celebration > drinking > greeting > conversation > petting > reminder > idle
        if isSpeaking, let current = currentVoiceLine {
            if line.priority < current.priority {
                // Low priority cannot interrupt higher priority
                return false
            }
            // Higher or equal priority interrupts lower priority
            stopSpeaking(clearSubtitleImmediately: true)
        }
        
        // Cancel any pending subtitle dismiss timer
        subtitleDismissTask?.cancel()
        subtitleDismissTask = nil
        
        // Record timestamp for deduplication
        lastSpokenTimestamps[line.id] = now
        activeCompletionCallback = completion
        
        // Update published state
        currentVoiceLine = line
        currentSubtitle = line.localizedSubtitle
        isSpeaking = true
        
        // 3. Apple Speech Utterance Synthesis
        setupAudioSession()
        let text = line.localizedSubtitle
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = max(AVSpeechUtteranceMinimumSpeechRate, min(AVSpeechUtteranceMaximumSpeechRate, speechRate))
        utterance.pitchMultiplier = max(0.5, min(2.0, pitchMultiplier))
        utterance.volume = max(0.0, min(1.0, voiceVolume))
        utterance.postUtteranceDelay = postUtteranceDelay
        utterance.voice = currentResolvedVoiceInfo.voice ?? Self.selectBestVoice(isEnglish: LocaleHelper.isEnglish)
        
        synthesizer.speak(utterance)
        return true
    }
    
    /// Plays a random line for a given category.
    @discardableResult
    public func playRandom(
        for category: VoiceCategory,
        force: Bool = false,
        completion: (() -> Void)? = nil
    ) -> Bool {
        guard let line = BigYellowVoiceCatalog.randomLine(for: category) else {
            return false
        }
        return play(line, force: force, completion: completion)
    }
    
    /// Immediate stop / interrupt function.
    public func stopSpeaking(clearSubtitleImmediately: Bool = true) {
        subtitleDismissTask?.cancel()
        subtitleDismissTask = nil
        
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        
        isSpeaking = false
        if clearSubtitleImmediately {
            currentSubtitle = nil
            currentVoiceLine = nil
        }
        
        let callback = activeCompletionCallback
        activeCompletionCallback = nil
        callback?()
    }
    
    // MARK: - Subtitle Lifecycle Management
    
    private func handlePlaybackFinished() {
        isSpeaking = false
        
        let callback = activeCompletionCallback
        activeCompletionCallback = nil
        callback?()
        
        // Keep subtitle visible for a comfortable reading period (1.5s), then dismiss smoothly
        subtitleDismissTask?.cancel()
        subtitleDismissTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            guard !Task.isCancelled, let self = self else { return }
            if !self.isSpeaking {
                self.currentSubtitle = nil
                self.currentVoiceLine = nil
            }
        }
    }
    
    // MARK: - ScenePhase Background Handling
    
    /// App entering background: immediately stops speech and cleans up to prevent background leaks.
    public func pauseForBackground() {
        stopSpeaking(clearSubtitleImmediately: true)
    }
    
    /// App entering foreground: ensures audio session is active and healthy.
    public func resumeForForeground() {
        setupAudioSession()
        refreshResolvedVoice()
    }
    
    // MARK: - Preview Feature for Settings
    
    /// Preview voice sample in Settings with cute greeting line, optionally auditioning a specific voice.
    public func previewVoice(identifier: String? = nil, sampleText: String? = nil) {
        let text = sampleText ?? (LocaleHelper.isEnglish ? "Hello master, remember to drink water!" : "主人～我是大黃，記得喝水喔！")
        let voiceToUse: AVSpeechSynthesisVoice?
        if let id = identifier, let found = AVSpeechSynthesisVoice.speechVoices().first(where: { $0.identifier == id }) {
            voiceToUse = found
        } else {
            voiceToUse = currentResolvedVoiceInfo.voice ?? Self.selectBestVoice(isEnglish: LocaleHelper.isEnglish)
        }
        
        stopSpeaking(clearSubtitleImmediately: true)
        setupAudioSession()
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = max(AVSpeechUtteranceMinimumSpeechRate, min(AVSpeechUtteranceMaximumSpeechRate, speechRate))
        utterance.pitchMultiplier = max(0.5, min(2.0, pitchMultiplier))
        utterance.volume = max(0.0, min(1.0, voiceVolume))
        utterance.postUtteranceDelay = postUtteranceDelay
        utterance.voice = voiceToUse
        
        isSpeaking = true
        currentSubtitle = text
        synthesizer.speak(utterance)
    }
    
    // MARK: - Testing Utilities
    
    /// Clears deduplication timestamps for deterministic unit testing.
    public func resetDeduplicationForTesting() {
        lastSpokenTimestamps.removeAll()
    }
    
    /// Simulates finishing playback for unit testing environments.
    public func simulatePlaybackFinishedForTesting() {
        handlePlaybackFinished()
    }
    
    // MARK: - AVSpeechSynthesizerDelegate
    
    nonisolated public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.handlePlaybackFinished()
        }
    }
    
    nonisolated public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.handlePlaybackFinished()
        }
    }
}
