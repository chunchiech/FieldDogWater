//
//  DogInteractionManager.swift
//  FieldDogWater
//
//  Created by Antigravity on 2026/11/4.
//

import Foundation
import SwiftUI
import Combine

/// Unified central manager for Da Huang (大黃) virtual pet interaction, state machine, and gesture handling.
@MainActor
public final class DogInteractionManager: ObservableObject {
    public static let shared = DogInteractionManager()
    
    // MARK: - Persistence Keys
    
    public static let animationEnabledKey = "dog_interaction_animation_enabled"
    public static let interactionFrequencyKey = "dog_interaction_frequency"
    
    // MARK: - Published Properties
    
    @Published public private(set) var currentState: DogInteractionState = .idle
    @Published public private(set) var consecutivePetCount: Int = 0
    @Published public private(set) var lastPettingType: PettingType? = nil
    
    @Published public var isAnimationEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isAnimationEnabled, forKey: Self.animationEnabledKey)
            if !isAnimationEnabled && currentState != .idle {
                resetToIdle()
            }
        }
    }
    
    @Published public var interactionFrequency: Double {
        didSet {
            UserDefaults.standard.set(interactionFrequency, forKey: Self.interactionFrequencyKey)
        }
    }
    
    public var isSleeping: Bool {
        currentState == .sleeping
    }
    
    // MARK: - Event Hooks (Decoupled from voice & conversation)
    
    /// Optional listener for interaction triggers (used by DogVoiceManager or analytics without circular dependencies).
    public var onInteractionTriggered: ((DogInteractionState) -> Void)?
    
    // MARK: - Private Task Management
    
    private var autoReturnTask: Task<Void, Never>? = nil
    private var idleSleepTask: Task<Void, Never>? = nil
    private var consecutivePetResetTask: Task<Void, Never>? = nil
    private var lastBodyAction: CuteActionType? = nil
    private let idleSleepThreshold: TimeInterval = 25.0 // Auto-sleep after 25s of inactivity
    
    // MARK: - Initialization
    
    private init() {
        if UserDefaults.standard.object(forKey: Self.animationEnabledKey) == nil {
            self.isAnimationEnabled = true
            UserDefaults.standard.set(true, forKey: Self.animationEnabledKey)
        } else {
            self.isAnimationEnabled = UserDefaults.standard.bool(forKey: Self.animationEnabledKey)
        }
        
        let storedFreq = UserDefaults.standard.double(forKey: Self.interactionFrequencyKey)
        self.interactionFrequency = storedFreq > 0 ? storedFreq : 1.0
        
        restartIdleSleepTimer()
    }
    
    // MARK: - Core Transition Handler
    
    /// Requests a transition to `nextState`. Respects priority hierarchy and manages auto-return.
    @discardableResult
    public func requestTransition(to nextState: DogInteractionState, force: Bool = false) -> Bool {
        guard isAnimationEnabled || nextState == .idle else {
            return false
        }
        
        if !force && !currentState.canTransition(to: nextState) {
            print("[DogInteractionManager] Transition rejected: current \(currentState) has higher priority than \(nextState)")
            return false
        }
        
        // Cancel existing auto-return timer
        autoReturnTask?.cancel()
        autoReturnTask = nil
        
        currentState = nextState
        restartIdleSleepTimer()
        
        // Notify listener
        onInteractionTriggered?(nextState)
        
        // Schedule auto-return to idle if duration is defined
        if let duration = nextState.autoReturnDuration {
            let adjustedDuration = duration / max(0.5, interactionFrequency)
            autoReturnTask = Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: UInt64(adjustedDuration * 1_000_000_000))
                guard !Task.isCancelled, let self = self else { return }
                if self.currentState == nextState {
                    self.currentState = .idle
                }
            }
        }
        
        return true
    }
    
    // MARK: - Public Gesture & Interaction Actions
    
    /// User touches Da Huang's head (摸頭)
    public func petHead() {
        incrementConsecutivePet()
        if consecutivePetCount >= 4 {
            triggerContinuousPetting()
            return
        }
        
        lastPettingType = .head
        requestTransition(to: .petting(.head))
    }
    
    /// User touches Da Huang's ears (摸耳朵)
    public func petEars() {
        incrementConsecutivePet()
        lastPettingType = .ears
        requestTransition(to: .petting(.ears))
    }
    
    /// User touches Da Huang's body (摸身體) with anti-repeat randomization
    public func petBody() {
        incrementConsecutivePet()
        
        // Anti-repeat selection
        let allActions: [CuteActionType] = [.bounce, .playfulWiggle, .gentleStretch]
        let candidate = allActions.filter { $0 != lastBodyAction }.randomElement() ?? .bounce
        lastBodyAction = candidate
        
        lastPettingType = .body(candidate)
        requestTransition(to: .petting(.body(candidate)))
    }
    
    /// User touches Da Huang's belly (摸肚子 / 翻肚)
    public func petBelly() {
        incrementConsecutivePet()
        
        // If petted multiple times, chance to trigger a full belly roll
        if consecutivePetCount >= 2 || Double.random(in: 0...1) < 0.45 {
            triggerBellyRoll()
        } else {
            lastPettingType = .belly
            requestTransition(to: .petting(.belly))
        }
    }
    
    /// User performs continuous petting gesture (連續撫摸陶醉)
    public func triggerContinuousPetting() {
        lastPettingType = .continuous
        requestTransition(to: .petting(.continuous), force: true)
    }
    
    /// Triggers Da Huang's belly roll (翻肚)
    public func triggerBellyRoll() {
        lastPettingType = .bellyRoll
        requestTransition(to: .petting(.bellyRoll))
    }
    
    /// Triggers Da Huang's nuzzle gesture (蹭蹭)
    public func triggerNuzzle() {
        lastPettingType = .nuzzle
        requestTransition(to: .petting(.nuzzle))
    }
    
    /// Triggers happy drinking jump (喝水成功)
    public func triggerDrinkingSuccess() {
        consecutivePetCount = 0
        requestTransition(to: .drinking, force: true)
    }
    
    /// Triggers celebration goal animation (目標達成慶祝)
    public func triggerGoalCelebration() {
        consecutivePetCount = 0
        requestTransition(to: .celebration, force: true)
    }
    
    /// Triggers morning or daily first launch greeting (打招呼)
    public func triggerGreeting() {
        requestTransition(to: .greeting)
    }
    
    /// Puts Da Huang into sleeping state (睡覺)
    public func sleep() {
        autoReturnTask?.cancel()
        autoReturnTask = nil
        currentState = .sleeping
        consecutivePetCount = 0
    }
    
    /// Wakes Da Huang from sleep (喚醒)
    public func wakeUp() {
        guard currentState == .sleeping else { return }
        currentState = .idle
        restartIdleSleepTimer()
    }
    
    /// Immediately resets to idle
    public func resetToIdle() {
        autoReturnTask?.cancel()
        autoReturnTask = nil
        currentState = .idle
        consecutivePetCount = 0
        restartIdleSleepTimer()
    }
    
    // MARK: - Consecutive Pet Counter Management
    
    private func incrementConsecutivePet() {
        consecutivePetCount += 1
        consecutivePetResetTask?.cancel()
        consecutivePetResetTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 1_600_000_000) // Reset combo after 1.6s of inactivity
            guard !Task.isCancelled, let self = self else { return }
            self.consecutivePetCount = 0
        }
    }
    
    // MARK: - Idle & Sleep Timer
    
    public func restartIdleSleepTimer() {
        idleSleepTask?.cancel()
        idleSleepTask = Task { @MainActor [weak self] in
            guard let self = self else { return }
            try? await Task.sleep(nanoseconds: UInt64(self.idleSleepThreshold * 1_000_000_000))
            guard !Task.isCancelled else { return }
            if self.currentState == .idle {
                self.sleep()
            }
        }
    }
    
    // MARK: - Lifecycle Management (Background / Foreground)
    
    /// Call when scene moves to background to save CPU and battery
    public func pauseForBackground() {
        autoReturnTask?.cancel()
        autoReturnTask = nil
        idleSleepTask?.cancel()
        idleSleepTask = nil
        consecutivePetResetTask?.cancel()
        consecutivePetResetTask = nil
        
        // If actively playing an interactive animation, settle to sleeping or idle
        if currentState != .sleeping {
            currentState = .idle
        }
    }
    
    /// Call when scene returns to foreground
    public func resumeForForeground() {
        restartIdleSleepTimer()
    }
}
