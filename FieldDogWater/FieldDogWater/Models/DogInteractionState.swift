//
//  DogInteractionState.swift
//  FieldDogWater
//
//  Created by Antigravity on 2026/11/4.
//

import Foundation

/// Specific petting type on Da Huang (大黃)
public enum PettingType: Equatable, Hashable {
    case head           // 摸頭：歪頭、陶醉閉眼、冒愛心
    case ears           // 摸耳朵：雙耳抖動外展、瞇瞇眼
    case body(CuteActionType) // 摸身體：隨機小彈跳、扭屁股、伸懶腰
    case belly          // 摸肚子：抬起前爪、舒服微仰
    case bellyRoll      // 翻肚：身體傾轉、露出肚皮、四爪放鬆蜷縮、尾巴晃動
    case continuous     // 連續撫摸：陶醉笑眼、尾巴高速擺動、連續冒愛心
    case nuzzle         // 蹭蹭：頭部緩慢左右往復蹭手心
}

/// Specific playing action type
public enum PlayActionType: String, CaseIterable, Equatable, Hashable {
    case bounce         // 原地跳躍
    case playfulWiggle  // 扭動身體
    case gentleStretch  // 伸懶腰
}

/// Unified virtual companion interaction state for Da Huang
public enum DogInteractionState: Equatable, Hashable {
    case idle                       // 待機：自然呼吸、定時眨眼
    case greeting                   // 初次開啟或打招呼
    case petting(PettingType)       // 撫摸互動（頭/耳/身/肚/翻肚/連續/蹭蹭）
    case playing(PlayActionType)    // 玩耍動作
    case speaking                   // 語音播放中（張口說話動態）
    case happy                      // 一般開心反饋
    case sleeping                   // 沉睡模式：呼吸變緩、瞇眼、zZZ氣泡
    case drinking                   // 成功喝水：水花星光迸發、跳躍
    case celebration                // 目標達成：金光大跳躍、皇冠閃爍
    
    // MARK: - Priority Hierarchy
    
    /// Numerical priority for state transitions. Higher priority can preempt lower priority.
    public var priority: Int {
        switch self {
        case .celebration:
            return 100
        case .drinking:
            return 90
        case .greeting:
            return 75
        case .petting(.bellyRoll):
            return 65
        case .petting(.continuous):
            return 60
        case .petting:
            return 50
        case .playing:
            return 45
        case .speaking:
            return 40
        case .happy:
            return 30
        case .sleeping:
            return 20
        case .idle:
            return 0
        }
    }
    
    /// Whether this state can be preempted by `nextState`.
    public func canTransition(to nextState: DogInteractionState) -> Bool {
        if self == nextState {
            return true
        }
        // Transition to .idle is always permitted (e.g. animation finished or manual reset)
        if nextState == .idle {
            return true
        }
        // Critical states (.celebration, .drinking) cannot be interrupted by lower priority actions
        if self.priority >= 90 && nextState.priority < self.priority {
            return false
        }
        // When sleeping, any touch or higher priority state can wake the puppy up
        if self == .sleeping {
            return true
        }
        // General rule: transition allowed if nextState has equal or higher priority
        return nextState.priority >= self.priority
    }
    
    // MARK: - Auto Return Duration
    
    /// Recommended animation duration before returning to `.idle`.
    /// Returns `nil` for standing states like `.idle` and `.sleeping`.
    public var autoReturnDuration: TimeInterval? {
        switch self {
        case .idle, .sleeping:
            return nil
        case .celebration:
            return 2.5
        case .drinking:
            return 1.4
        case .greeting:
            return 2.0
        case .petting(let type):
            switch type {
            case .head:
                return 1.8
            case .ears:
                return 1.5
            case .body:
                return 1.2
            case .belly:
                return 1.6
            case .bellyRoll:
                return 2.2
            case .continuous:
                return 2.4
            case .nuzzle:
                return 1.8
            }
        case .playing:
            return 1.3
        case .speaking:
            return 2.0
        case .happy:
            return 1.5
        }
    }
    
    // MARK: - Legacy Puppet State Compatibility
    
    /// Converts to legacy `DogPuppetState` for backward compatibility with existing views.
    public var legacyPuppetState: DogPuppetState {
        switch self {
        case .idle:
            return .normal
        case .greeting:
            return .reminderPrompt
        case .petting(let type):
            switch type {
            case .head, .ears, .nuzzle, .continuous, .belly, .bellyRoll:
                return .spoiledNuzzle
            case .body(let action):
                return .cuteAction(action)
            }
        case .playing(let action):
            return .cuteAction(CuteActionType(rawValue: action.rawValue) ?? .bounce)
        case .speaking, .happy:
            return .normal
        case .sleeping:
            return .idleRest
        case .drinking:
            return .happyJump
        case .celebration:
            return .celebrateGoal
        }
    }
}
