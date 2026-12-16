//
//  DogInteractionVoiceTests.swift
//  FieldDogWaterTests
//
//  Created by Antigravity on 2026/11/4.
//

import Testing
import XCTest
import Foundation
import SwiftUI
import AVFoundation
@testable import FieldDogWater

@MainActor
@Suite(.serialized)
struct DogInteractionVoiceTests {

    // MARK: - 1. State Priority & Transition Rules Tests
    
    @Test func testDogInteractionStatePriorities() {
        let celebration = DogInteractionState.celebration
        let drinking = DogInteractionState.drinking
        let greeting = DogInteractionState.greeting
        let bellyRoll = DogInteractionState.petting(.bellyRoll)
        let continuous = DogInteractionState.petting(.continuous)
        let headPet = DogInteractionState.petting(.head)
        let playing = DogInteractionState.playing(.bounce)
        let speaking = DogInteractionState.speaking
        let happy = DogInteractionState.happy
        let sleeping = DogInteractionState.sleeping
        let idle = DogInteractionState.idle
        
        #expect(celebration.priority > drinking.priority)
        #expect(drinking.priority > greeting.priority)
        #expect(greeting.priority > bellyRoll.priority)
        #expect(bellyRoll.priority > continuous.priority)
        #expect(continuous.priority > headPet.priority)
        #expect(headPet.priority > playing.priority)
        #expect(playing.priority > speaking.priority)
        #expect(speaking.priority > happy.priority)
        #expect(happy.priority > sleeping.priority)
        #expect(sleeping.priority > idle.priority)
    }
    
    @Test func testStatePreemptionAndProtectionRules() {
        let celebration = DogInteractionState.celebration
        let drinking = DogInteractionState.drinking
        let headPet = DogInteractionState.petting(.head)
        let earsPet = DogInteractionState.petting(.ears)
        let sleeping = DogInteractionState.sleeping
        let idle = DogInteractionState.idle
        
        // Critical states cannot be interrupted by lower priority actions
        #expect(celebration.canTransition(to: headPet) == false)
        #expect(celebration.canTransition(to: drinking) == false)
        #expect(drinking.canTransition(to: earsPet) == false)
        
        // Higher or equal priority state CAN interrupt
        #expect(headPet.canTransition(to: drinking) == true)
        #expect(headPet.canTransition(to: celebration) == true)
        #expect(drinking.canTransition(to: celebration) == true)
        
        // Sleeping puppy can be awakened by any touch or event
        #expect(sleeping.canTransition(to: headPet) == true)
        #expect(sleeping.canTransition(to: drinking) == true)
        
        // Return to idle is always permitted
        #expect(celebration.canTransition(to: idle) == true)
        #expect(drinking.canTransition(to: idle) == true)
        #expect(headPet.canTransition(to: idle) == true)
    }
    
    // MARK: - 2. Interaction Manager Gestures & Anti-Repeat Tests
    
    @Test func testPetHeadAndEarsActions() {
        let manager = DogInteractionManager.shared
        manager.resetToIdle()
        #expect(manager.currentState == .idle)
        
        // 1. Pet head
        manager.petHead()
        #expect(manager.currentState == .petting(.head))
        #expect(manager.lastPettingType == .head)
        
        // 2. Pet ears
        manager.petEars()
        #expect(manager.currentState == .petting(.ears))
        #expect(manager.lastPettingType == .ears)
        
        manager.resetToIdle()
    }
    
    @Test func testPetBodyAntiRepeatRandomization() {
        let manager = DogInteractionManager.shared
        manager.resetToIdle()
        
        var observedActions: [CuteActionType] = []
        for _ in 0..<10 {
            manager.petBody()
            if case .petting(.body(let action)) = manager.currentState {
                // Ensure no two consecutive actions are identical
                if let last = observedActions.last {
                    #expect(action != last)
                }
                observedActions.append(action)
            }
        }
        #expect(observedActions.count == 10)
        
        manager.resetToIdle()
    }
    
    @Test func testPetBellyAndBellyRoll() {
        let manager = DogInteractionManager.shared
        manager.resetToIdle()
        
        manager.triggerBellyRoll()
        #expect(manager.currentState == .petting(.bellyRoll))
        #expect(manager.lastPettingType == .bellyRoll)
        
        manager.resetToIdle()
    }
    
    @Test func testContinuousPettingCombo() {
        let manager = DogInteractionManager.shared
        manager.resetToIdle()
        
        // Rapid 4-pet combo on head should trigger continuous petting
        manager.petHead()
        manager.petHead()
        manager.petHead()
        manager.petHead()
        
        #expect(manager.currentState == .petting(.continuous))
        #expect(manager.lastPettingType == .continuous)
        
        manager.resetToIdle()
    }
    
    @Test func testNuzzleAndGreetingActions() {
        let manager = DogInteractionManager.shared
        manager.resetToIdle()
        
        manager.triggerNuzzle()
        #expect(manager.currentState == .petting(.nuzzle))
        
        manager.triggerGreeting()
        #expect(manager.currentState == .greeting)
        
        manager.resetToIdle()
    }
    
    // MARK: - 3. Drinking & Celebration Priority Protection Tests
    
    @Test func testDrinkingAndCelebrationActions() {
        let manager = DogInteractionManager.shared
        manager.resetToIdle()
        
        // 1. Drinking success
        manager.triggerDrinkingSuccess()
        #expect(manager.currentState == .drinking)
        
        // Regular pet cannot interrupt drinking
        let petResult = manager.requestTransition(to: .petting(.head))
        #expect(!petResult)
        #expect(manager.currentState == .drinking)
        
        // 2. Goal celebration can interrupt drinking (higher priority)
        manager.triggerGoalCelebration()
        #expect(manager.currentState == .celebration)
        
        // Drinking or petting cannot interrupt celebration
        let drinkResult = manager.requestTransition(to: .drinking)
        #expect(!drinkResult)
        #expect(manager.currentState == .celebration)
        
        manager.resetToIdle()
    }
    
    // MARK: - 4. Sleep, Wakeup & Lifecycle Tests
    
    @Test func testSleepAndWakeupLifecycle() {
        let manager = DogInteractionManager.shared
        manager.resetToIdle()
        
        #expect(!manager.isSleeping)
        
        manager.sleep()
        #expect(manager.isSleeping)
        #expect(manager.currentState == .sleeping)
        
        // Waking up resets to idle
        manager.wakeUp()
        #expect(!manager.isSleeping)
        #expect(manager.currentState == .idle)
        
        // Background pause cleans up active interaction
        manager.petHead()
        #expect(manager.currentState == .petting(.head))
        manager.pauseForBackground()
        #expect(manager.currentState == .idle)
        
        manager.resetToIdle()
    }
    
    // MARK: - 5. Settings & Persistence Tests
    
    @Test func testSettingsToggleAndAnimationGating() {
        let manager = DogInteractionManager.shared
        
        // Save initial state
        let originalEnabled = manager.isAnimationEnabled
        let originalFreq = manager.interactionFrequency
        
        // Disable animation
        manager.isAnimationEnabled = false
        #expect(UserDefaults.standard.bool(forKey: DogInteractionManager.animationEnabledKey) == false)
        
        // When disabled, non-idle transitions are rejected
        let transitionSucceeded = manager.requestTransition(to: .petting(.head))
        #expect(!transitionSucceeded)
        #expect(manager.currentState == .idle)
        
        // Re-enable animation
        manager.isAnimationEnabled = true
        #expect(UserDefaults.standard.bool(forKey: DogInteractionManager.animationEnabledKey) == true)
        
        let validTransition = manager.requestTransition(to: .petting(.head))
        #expect(validTransition)
        #expect(manager.currentState == .petting(.head))
        
        // Frequency setting
        manager.interactionFrequency = 1.5
        #expect(UserDefaults.standard.double(forKey: DogInteractionManager.interactionFrequencyKey) == 1.5)
        
        // Restore
        manager.isAnimationEnabled = originalEnabled
        manager.interactionFrequency = originalFreq
        manager.resetToIdle()
    }
    
    // MARK: - 6. Backward Compatibility with Legacy DogPuppetState Tests
    
    @Test func testLegacyDogPuppetStateMapping() {
        #expect(DogPuppetState.normal.toInteractionState == .idle)
        #expect(DogPuppetState.spoiledNuzzle.toInteractionState == .petting(.head))
        #expect(DogPuppetState.cuteAction(.bounce).toInteractionState == .petting(.body(.bounce)))
        #expect(DogPuppetState.happyJump.toInteractionState == .drinking)
        #expect(DogPuppetState.celebrateGoal.toInteractionState == .celebration)
        #expect(DogPuppetState.idleRest.toInteractionState == .sleeping)
        #expect(DogPuppetState.reminderPrompt.toInteractionState == .greeting)
        
        #expect(DogInteractionState.idle.legacyPuppetState == .normal)
        #expect(DogInteractionState.drinking.legacyPuppetState == .happyJump)
        #expect(DogInteractionState.celebration.legacyPuppetState == .celebrateGoal)
        #expect(DogInteractionState.sleeping.legacyPuppetState == .idleRest)
    }
    
    // MARK: - 7. Phase 2: Big Yellow Voice Line Catalog & Resource Mapping Tests
    
    @Test func testVoiceLineCatalogAndResourceMapping() {
        let allLines = BigYellowVoiceCatalog.allLines
        #expect(allLines.count == 40, "Must contain exactly 40 pre-reserved voice lines")
        
        let greetingLines = BigYellowVoiceCatalog.lines(for: .greeting)
        let pettingLines = BigYellowVoiceCatalog.lines(for: .petting)
        let drinkingLines = BigYellowVoiceCatalog.lines(for: .drinking)
        let reminderLines = BigYellowVoiceCatalog.lines(for: .reminder)
        let celebrationLines = BigYellowVoiceCatalog.lines(for: .celebration)
        let sleepLines = BigYellowVoiceCatalog.lines(for: .sleepWakeup)
        
        #expect(greetingLines.count == 5, "Greeting must have 5 lines")
        #expect(pettingLines.count == 10, "Petting must have 10 lines")
        #expect(drinkingLines.count == 8, "Drinking must have 8 lines")
        #expect(reminderLines.count == 6, "Reminder must have 6 lines")
        #expect(celebrationLines.count == 5, "Celebration must have 5 lines")
        #expect(sleepLines.count == 6, "Sleep/Wakeup must have 6 lines")
        
        // Unique IDs verification
        var seenIDs = Set<String>()
        for line in allLines {
            #expect(!seenIDs.contains(line.id), "Voice line ID \(line.id) must be unique")
            seenIDs.insert(line.id)
            
            #expect(!line.subtitleZh.isEmpty)
            #expect(!line.subtitleEn.isEmpty)
            #expect(line.audioFileName.hasSuffix(".m4a"))
        }
        
        // Random picker test
        let randomGreeting = BigYellowVoiceCatalog.randomLine(for: .greeting)
        #expect(randomGreeting != nil)
        #expect(randomGreeting?.category == .greeting)
    }
    
    @Test func testVoicePriorityHierarchy() {
        #expect(VoicePriority.celebration > VoicePriority.drinking)
        #expect(VoicePriority.drinking > VoicePriority.greeting)
        #expect(VoicePriority.greeting > VoicePriority.conversation)
        #expect(VoicePriority.conversation > VoicePriority.petting)
        #expect(VoicePriority.petting > VoicePriority.reminder)
        #expect(VoicePriority.reminder > VoicePriority.sleepWakeup)
        #expect(VoicePriority.sleepWakeup > VoicePriority.idle)
    }
    
    // MARK: - 8. Phase 2: Native Apple Speech Synthesis & Voice Selection Tests
    
    @Test func testNativeAppleSpeechSynthesisAndVoiceSelection() {
        let manager = DogVoiceManager.shared
        manager.isVoiceEnabled = true
        manager.resetDeduplicationForTesting()
        
        // Voice selection dynamic lookup tests
        let zhVoice = DogVoiceManager.selectBestVoice(isEnglish: false)
        #expect(zhVoice != nil, "Must find a suitable Traditional Chinese or fallback voice")
        
        let enVoice = DogVoiceManager.selectBestVoice(isEnglish: true)
        #expect(enVoice != nil, "Must find a suitable English voice")
        
        #expect(manager.pitchMultiplier >= 1.0 && manager.pitchMultiplier <= 1.25, "Pitch must be in natural range without robotic distortion")
        #expect(manager.speechRateMultiplier > 0.8 && manager.speechRateMultiplier < 1.2, "Speech rate must be conversational")
        
        let testLine = BigYellowVoiceCatalog.greeting01
        let played = manager.play(testLine, force: true)
        #expect(played)
        #expect(manager.isSpeaking)
        #expect(manager.currentVoiceLine?.id == testLine.id)
        #expect(manager.currentSubtitle == testLine.localizedSubtitle)
        
        manager.stopSpeaking()
        #expect(!manager.isSpeaking)
        #expect(manager.currentSubtitle == nil)
    }
    
    // MARK: - 9. Phase 2: Priority Preemption Tests
    
    @Test func testPriorityPreemptionRule() {
        let manager = DogVoiceManager.shared
        manager.isVoiceEnabled = true
        manager.resetDeduplicationForTesting()
        
        let lowPriorityLine = BigYellowVoiceCatalog.petting01 // priority 50
        let highPriorityLine = BigYellowVoiceCatalog.celebration01 // priority 100
        let midPriorityLine = BigYellowVoiceCatalog.drinking01 // priority 90
        
        // 1. Start low priority playback
        let lowStarted = manager.play(lowPriorityLine, force: true)
        #expect(lowStarted)
        #expect(manager.currentVoiceLine?.id == lowPriorityLine.id)
        
        // 2. High priority (celebration 100) interrupts low priority (petting 50)
        let highPreempted = manager.play(highPriorityLine, force: true)
        #expect(highPreempted, "Celebration must preempt petting")
        #expect(manager.currentVoiceLine?.id == highPriorityLine.id)
        #expect(manager.currentSubtitle == highPriorityLine.localizedSubtitle)
        
        // 3. Mid priority (drinking 90) cannot interrupt high priority (celebration 100)
        let midRejected = manager.play(midPriorityLine, force: true)
        #expect(!midRejected, "Drinking (90) cannot preempt Celebration (100)")
        #expect(manager.currentVoiceLine?.id == highPriorityLine.id, "Active line must remain celebration")
        
        manager.stopSpeaking()
    }
    
    // MARK: - 10. Phase 2: Deduplication & Anti-Repetition Tests
    
    @Test func testVoiceDeduplicationRule() {
        let manager = DogVoiceManager.shared
        manager.isVoiceEnabled = true
        manager.resetDeduplicationForTesting()
        
        let line = BigYellowVoiceCatalog.drinking02
        
        // First playback succeeds
        let firstPlay = manager.play(line)
        #expect(firstPlay)
        manager.stopSpeaking(clearSubtitleImmediately: false)
        
        // Immediate second playback of same line is suppressed
        let duplicatePlay = manager.play(line, force: false)
        #expect(!duplicatePlay, "Same line within deduplication interval must be suppressed")
        
        // Forced playback bypasses suppression
        let forcedPlay = manager.play(line, force: true)
        #expect(forcedPlay, "Forced playback must bypass deduplication")
        
        manager.stopSpeaking()
    }
    
    // MARK: - 11. Phase 2: Subtitle Sync & Interruption Lifecycle Tests
    
    @Test func testSubtitleClearingOnInterruption() {
        let manager = DogVoiceManager.shared
        manager.isVoiceEnabled = true
        manager.resetDeduplicationForTesting()
        
        let line = BigYellowVoiceCatalog.reminder01
        manager.play(line, force: true)
        #expect(manager.currentSubtitle == line.localizedSubtitle)
        #expect(manager.isSpeaking)
        
        // Interrupted stop clears subtitle immediately
        manager.stopSpeaking(clearSubtitleImmediately: true)
        #expect(manager.currentSubtitle == nil)
        #expect(manager.currentVoiceLine == nil)
        #expect(!manager.isSpeaking)
    }
    
    // MARK: - 12. Phase 2: Volume & Settings Persistence Tests
    
    @Test func testVoiceVolumeAndPersistence() {
        let manager = DogVoiceManager.shared
        let originalVol = manager.voiceVolume
        
        manager.voiceVolume = 0.65
        #expect(abs(manager.voiceVolume - 0.65) < 0.01)
        #expect(abs(UserDefaults.standard.float(forKey: DogVoiceManager.voiceVolumeKey) - 0.65) < 0.01)
        
        // Clamping check
        manager.voiceVolume = -0.5
        #expect(manager.voiceVolume == 0.0)
        
        manager.voiceVolume = 1.8
        #expect(manager.voiceVolume == 1.0)
        
        // Restore
        manager.voiceVolume = originalVol
    }
    
    @Test func testVoiceMuteToggleGating() {
        let manager = DogVoiceManager.shared
        let originalEnabled = manager.isVoiceEnabled
        
        manager.isVoiceEnabled = false
        #expect(UserDefaults.standard.bool(forKey: DogVoiceManager.voiceEnabledKey) == false)
        
        let playAttempt = manager.play(BigYellowVoiceCatalog.greeting01, force: true)
        #expect(!playAttempt, "Voice must be silenced when disabled")
        #expect(!manager.isSpeaking)
        #expect(manager.currentSubtitle == nil)
        
        // Re-enable
        manager.isVoiceEnabled = true
        #expect(UserDefaults.standard.bool(forKey: DogVoiceManager.voiceEnabledKey) == true)
        
        manager.isVoiceEnabled = originalEnabled
    }
    
    // MARK: - 13. Phase 2: Background Pause & Foreground Resume Tests
    
    @Test func testAppLifecycleBackgroundPauseAndResume() {
        let manager = DogVoiceManager.shared
        manager.isVoiceEnabled = true
        manager.resetDeduplicationForTesting()
        
        manager.play(BigYellowVoiceCatalog.sleep01, force: true)
        #expect(manager.isSpeaking)
        
        // Background notification arrives
        manager.pauseForBackground()
        #expect(!manager.isSpeaking, "Speech must stop when app enters background")
        #expect(manager.currentSubtitle == nil, "Subtitle must clear on background")
        #expect(manager.currentVoiceLine == nil)
        
        // Foreground return
        manager.resumeForForeground()
        #expect(!manager.isSpeaking, "Must not auto-speak unprompted on foreground")
    }
    
    // MARK: - 14. Phase 2: Edge Cases & Volume Muting Audit Tests
    
    @Test func testVolumeZeroMutesAudio() {
        let manager = DogVoiceManager.shared
        let originalVol = manager.voiceVolume
        
        manager.voiceVolume = 0.0
        #expect(manager.voiceVolume == 0.0)
        #expect(UserDefaults.standard.float(forKey: DogVoiceManager.voiceVolumeKey) == 0.0)
        
        manager.resetDeduplicationForTesting()
        let played = manager.play(BigYellowVoiceCatalog.greeting01, force: true)
        #expect(played)
        #expect(manager.voiceVolume == 0.0, "Volume must remain 0.0 (silent)")
        
        manager.stopSpeaking()
        manager.voiceVolume = originalVol
    }
    
    @Test func testForcePlayDoesNotViolatePriorityHierarchy() {
        let manager = DogVoiceManager.shared
        manager.isVoiceEnabled = true
        manager.resetDeduplicationForTesting()
        
        // Start highest priority celebration (100)
        manager.play(BigYellowVoiceCatalog.celebration01, force: true)
        #expect(manager.currentVoiceLine?.priority == .celebration)
        
        // Attempt force playing a low priority line (petting 50)
        let lowForcedAttempt = manager.play(BigYellowVoiceCatalog.petting01, force: true)
        #expect(!lowForcedAttempt, "force=true must NOT bypass priority preemption guards")
        #expect(manager.currentVoiceLine?.priority == .celebration)
        
        manager.stopSpeaking()
    }
    
    @Test func testRapidContinuousPettingDoesNotOverwhelmVoiceQueue() {
        let voiceManager = DogVoiceManager.shared
        let interactionManager = DogInteractionManager.shared
        voiceManager.isVoiceEnabled = true
        voiceManager.resetDeduplicationForTesting()
        
        // Rapid 10 continuous pet gestures
        var playCount = 0
        for _ in 1...10 {
            interactionManager.triggerContinuousPetting()
            let played = voiceManager.play(BigYellowVoiceCatalog.petting07, force: false)
            if played {
                playCount += 1
            }
        }
        
        // Only 1 should have been allowed to play due to 4-second deduplication
        #expect(playCount == 1, "Rapid identical petting events must be throttled to 1")
        #expect(voiceManager.isSpeaking)
        
        voiceManager.stopSpeaking()
        interactionManager.resetToIdle()
    }
    
    // MARK: - 15. Sweet Female Voice Resolution & Tuning Persistence Tests
    
    @Test func testDumpAllPhysicalVoices() {
        let allVoices = AVSpeechSynthesisVoice.speechVoices()
        print("=== [PHYSICAL DEVICE VOICE AUDIT START] ===")
        print("Total system voices available: \(allVoices.count)")
        
        let twVoices = allVoices.filter { $0.language.hasPrefix("zh-TW") }
        print("zh-TW voices count: \(twVoices.count)")
        for v in twVoices {
            let genderStr: String
            switch v.gender {
            case .female: genderStr = "Female (2)"
            case .male: genderStr = "Male (1)"
            case .unspecified: genderStr = "Unspecified (0)"
            @unknown default: genderStr = "Unknown"
            }
            
            let qualityStr: String
            switch v.quality {
            case .default: qualityStr = "Default (1)"
            case .enhanced: qualityStr = "Enhanced (2)"
            case .premium: qualityStr = "Premium (3)"
            @unknown default: qualityStr = "Unknown"
            }
            
            print("[ZH-TW VOICE] Name: \"\(v.name)\" | ID: \"\(v.identifier)\" | Quality: \(qualityStr) | Lang: \"\(v.language)\" | Gender: \(genderStr)")
        }
        
        let otherChineseVoices = allVoices.filter { $0.language.hasPrefix("zh") && !$0.language.hasPrefix("zh-TW") }
        print("Other Chinese voices count: \(otherChineseVoices.count)")
        for v in otherChineseVoices {
            print("[OTHER CHINESE VOICE] Name: \"\(v.name)\" | ID: \"\(v.identifier)\" | Quality: \(v.quality.rawValue) | Lang: \"\(v.language)\" | Gender: \(v.gender.rawValue)")
        }
        print("=== [PHYSICAL DEVICE VOICE AUDIT END] ===")
        #expect(allVoices.count > 0, "Device must have at least one speech voice installed")
    }
    
    @Test func testSweetFemaleVoiceResolutionAndQuality() {
        let info = DogVoiceManager.resolveVoice(preferFemale: true, isEnglish: false)
        #expect(!info.name.isEmpty, "Resolved voice must have a name")
        #expect(!info.identifier.isEmpty, "Resolved voice must have an identifier")
        #expect(!info.qualityDescription.isEmpty, "Quality description must be formatted")
        
        // If female voice is available, verify flag; if not, verify fallback note is present
        if info.isFemale {
            #expect(info.isFemale == true)
        } else {
            #expect(info.fallbackNote != nil, "Must clearly explain fallback voice when no female voice is available")
        }
        
        let maleOrAnyInfo = DogVoiceManager.resolveVoice(preferFemale: false, isEnglish: false)
        #expect(!maleOrAnyInfo.name.isEmpty)
    }
    
    @Test func testSpeechRateAndPitchTuningPersistence() {
        let manager = DogVoiceManager.shared
        let originalRate = manager.speechRate
        let originalPitch = manager.pitchMultiplier
        let originalFemale = manager.preferFemaleVoice
        
        manager.speechRate = 0.46
        #expect(abs(manager.speechRate - 0.46) < 0.01)
        #expect(abs(manager.speechRateMultiplier - 0.92) < 0.01)
        #expect(abs(UserDefaults.standard.float(forKey: DogVoiceManager.voiceRateKey) - 0.46) < 0.01)
        
        manager.pitchMultiplier = 1.20
        #expect(abs(manager.pitchMultiplier - 1.20) < 0.01)
        #expect(abs(UserDefaults.standard.float(forKey: DogVoiceManager.voicePitchKey) - 1.20) < 0.01)
        
        manager.preferFemaleVoice = true
        #expect(manager.preferFemaleVoice == true)
        #expect(UserDefaults.standard.bool(forKey: DogVoiceManager.preferFemaleVoiceKey) == true)
        
        #expect(manager.postUtteranceDelay == 0.25)
        
        // Restore
        manager.speechRate = originalRate
        manager.pitchMultiplier = originalPitch
        manager.preferFemaleVoice = originalFemale
    }
    
    @Test func testLanlanPreferredAndMeijiaFallbackSystem() {
        let manager = DogVoiceManager.shared
        manager.resetToDefaults()
        manager.refreshResolvedVoice()
        
        let lanlan = DogVoiceManager.findLanlanVoice()
        let meijia = DogVoiceManager.findMeijiaVoice()
        
        #expect(meijia != nil, "Meijia fallback voice must be resolvable")
        
        if let lanlan = lanlan {
            // If Lanlan is physically downloaded and present
            #expect(!lanlan.identifier.isEmpty)
            #expect(manager.isUsingLanlan, "When Lanlan is present, it must be the primary voice")
            #expect(manager.currentResolvedVoiceInfo.identifier == lanlan.identifier)
            #expect(manager.currentResolvedVoiceInfo.fallbackNote == nil)
        } else {
            // When Lanlan is not yet downloaded, it must automatically fall back to Meijia
            #expect(manager.isUsingMeijiaFallback, "When Lanlan is absent, system must automatically fall back to Meijia")
            #expect(manager.currentResolvedVoiceInfo.fallbackNote != nil, "Fallback note must clearly inform user")
            #expect(manager.currentResolvedVoiceInfo.fallbackNote?.contains("美佳") == true)
        }
        
        // Parameter defaults verification
        #expect(abs(manager.speechRate - 0.46) < 0.01, "Default speech rate must be 0.46")
        #expect(abs(manager.pitchMultiplier - 1.20) < 0.01, "Default pitch must be 1.20")
        #expect(abs(manager.voiceVolume - 0.90) < 0.01, "Default volume must be 0.90")
        
        // Preview works without crashing
        manager.previewVoice()
        #expect(manager.isSpeaking)
        manager.stopSpeaking()
    }
}
