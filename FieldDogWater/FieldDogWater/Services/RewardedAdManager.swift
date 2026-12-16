//
//  RewardedAdManager.swift
//  FieldDogWater
//
//  Created by Antigravity on 2026/11/4.
//

import UIKit
import Combine
import StoreKit
import GoogleMobileAds
import UserMessagingPlatform

@MainActor
public final class RewardedAdManager: NSObject, ObservableObject {
    public static let shared = RewardedAdManager()
    
    // MARK: - AdMob Identifiers
    
    /// Official AdMob App ID
    public static let productionAppID = "ca-app-pub-9011851536297498~2654819500"
    
    /// Official Rewarded Ad Unit ID for production release
    public static let productionAdUnitID = "ca-app-pub-9011851536297498/2196875697"
    
    /// Google Official Rewarded Ad Unit ID for development and testing
    public static let googleTestAdUnitID = "ca-app-pub-3940256099942544/1712485313"
    
    // MARK: - Ad Environment Isolation
    
    public enum AdEnvironment: String {
        case testMode = "Google Test Ads (Debug / TestFlight / Ad Hoc)"
        case productionAppStore = "Official Production AdMob (App Store Live)"
    }
    
    public enum AdAlertAction {
        case retryLoading
        case checkConsent
        case dismissOnly
    }
    
    public enum AdStatus: Equatable, CustomStringConvertible {
        case uninitialized
        case checkingConsent
        case consentRequiredNotGranted(reason: String)
        case initializingSDK
        case idle
        case loading
        case ready
        case failedToLoad(errorDescription: String, domain: String, code: Int)
        case presenting
        
        public var description: String {
            switch self {
            case .uninitialized:
                return "uninitialized"
            case .checkingConsent:
                return "checkingConsent"
            case .consentRequiredNotGranted(let reason):
                return "consentRequiredNotGranted(\(reason))"
            case .initializingSDK:
                return "initializingSDK"
            case .idle:
                return "idle"
            case .loading:
                return "loading"
            case .ready:
                return "ready"
            case .failedToLoad(let desc, let domain, let code):
                return "failedToLoad([\(domain) Code \(code)] \(desc))"
            case .presenting:
                return "presenting"
            }
        }
    }
    
    private static var cachedStoreKitEnvironment: AppStore.Environment? = nil
    
    /// Detects StoreKit 2 environment asynchronously (Xcode, Sandbox/TestFlight, Production)
    public static func refreshStoreKitEnvironment() async {
        if #available(iOS 16.0, *) {
            do {
                let result = try await AppTransaction.shared
                switch result {
                case .verified(let appTx), .unverified(let appTx, _):
                    cachedStoreKitEnvironment = appTx.environment
                    print("[AdMob] StoreKit AppTransaction environment detected: \(appTx.environment.rawValue)")
                }
            } catch {
                print("[AdMob] StoreKit AppTransaction check skipped: \(error.localizedDescription)")
            }
        }
    }
    
    /// Determines whether the runtime environment is an authentic App Store release.
    /// Returns false for:
    /// - Debug builds
    /// - Simulator builds
    /// - TestFlight builds (receipt points to sandboxReceipt or AppTransaction is sandbox)
    /// - Ad Hoc / Development profiles (embedded.mobileprovision present)
    public static var isProductionAppStoreEnvironment: Bool {
        #if DEBUG
        return false
        #else
        #if targetEnvironment(simulator)
        return false
        #else
        // 1. If embedded.mobileprovision is present, it's an Ad Hoc, Development, or Enterprise build
        if Bundle.main.path(forResource: "embedded", ofType: "mobileprovision") != nil {
            return false
        }
        // 2. If appStoreReceiptURL points to sandboxReceipt, it's running via TestFlight / Sandbox
        if let receiptURL = Bundle.main.appStoreReceiptURL, receiptURL.lastPathComponent == "sandboxReceipt" {
            return false
        }
        // 3. In StoreKit 2, sandbox/xcode environment indicates non-production App Store
        if let cachedEnv = cachedStoreKitEnvironment {
            if cachedEnv != .production {
                return false
            }
        }
        return true
        #endif
        #endif
    }
    
    /// Optional manual override to force test mode in production for QA testing.
    /// Note: To prevent accidental policy violations, overriding to production mode (false) 
    /// is STRICTLY FORBIDDEN and ignored when not running in an authentic App Store environment.
    @Published public var isTestModeOverride: Bool? = nil
    
    public var isTestMode: Bool {
        get {
            // 1. Fail-safe: If not an authentic App Store live environment (Debug, Simulator, Ad Hoc, TestFlight),
            // strictly enforce test mode. Overriding to production in test environments is NOT permitted.
            guard Self.isProductionAppStoreEnvironment else {
                return true
            }
            
            // 2. In authentic App Store live environment, default to false (Production Ads),
            // but allow an explicit override to true for QA testing.
            if let override = isTestModeOverride, override == true {
                return true
            }
            return false
        }
        set {
            // Only allow forcing test mode; never allow forcing production in non-production environments
            if !Self.isProductionAppStoreEnvironment && newValue == false {
                print("[AdMob Warning] Disallowed forcing production mode in non-AppStore environment. Test mode remains active.")
                isTestModeOverride = nil
                return
            }
            isTestModeOverride = newValue
        }
    }
    
    public var currentEnvironment: AdEnvironment {
        isTestMode ? .testMode : .productionAppStore
    }
    
    public var activeAdUnitID: String {
        isTestMode ? Self.googleTestAdUnitID : Self.productionAdUnitID
    }
    
    /// Diagnostic description of the current ad environment and UMP status
    public var environmentDescription: String {
        let hasEmbeddedProfile = Bundle.main.path(forResource: "embedded", ofType: "mobileprovision") != nil
        let receiptName = Bundle.main.appStoreReceiptURL?.lastPathComponent ?? "none"
        let canRequest = UMPConsentInformation.sharedInstance.canRequestAds
        let status = UMPConsentInformation.sharedInstance.consentStatus.rawValue
        let privacyRequirement = UMPConsentInformation.sharedInstance.privacyOptionsRequirementStatus.rawValue
        let storeKitEnv = Self.cachedStoreKitEnvironment?.rawValue ?? "unknown"
        return """
        [AdMob Environment Status]
        - Current Environment: \(currentEnvironment.rawValue)
        - Active Ad Unit ID: \(activeAdUnitID)
        - Is Test Mode: \(isTestMode) (Override: \(String(describing: isTestModeOverride)))
        - Is Production App Store: \(Self.isProductionAppStoreEnvironment)
        - Has Embedded MobileProvision: \(hasEmbeddedProfile)
        - App Store Receipt: \(receiptName)
        - StoreKit 2 Environment: \(storeKitEnv)
        - SDK Initialized: \(isSDKInitialized)
        - Ad Loaded: \(isAdLoaded) (isAdLoading: \(isAdLoading))
        - Ad Status: \(adStatus)
        - UMP canRequestAds: \(canRequest)
        - UMP consentStatus: \(status)
        - UMP privacyOptionsRequirementStatus: \(privacyRequirement)
        - UMP Request Consent Success: \(String(describing: umpRequestConsentSuccess))
        - UMP Request Consent Error: \(String(describing: umpRequestConsentError))
        - Last Load Error: \(String(describing: lastLoadError))
        - Last Error Code: \(String(describing: lastErrorCode))
        - Last Error Domain: \(String(describing: lastErrorDomain))
        """
    }
    
    // MARK: - Published State
    
    @Published public var isAdLoaded: Bool = false
    @Published public var isAdLoading: Bool = false
    @Published public var isShowingAd: Bool = false
    @Published public var lastErrorMessage: String? = nil
    @Published public var isPrivacyConsentGathered: Bool = false
    @Published public var isSDKInitialized: Bool = false
    @Published public var showAdNotReadyAlert: Bool = false
    @Published public var adNotReadyTitle: String = "廣告提示"
    @Published public var adNotReadyMessage: String = ""
    @Published public var adAlertAction: AdAlertAction = .retryLoading
    
    // Detailed Diagnostic Telemetry
    @Published public private(set) var adStatus: AdStatus = .uninitialized
    @Published public private(set) var lastErrorCode: Int? = nil
    @Published public private(set) var lastErrorDomain: String? = nil
    @Published public private(set) var lastLoadError: NSError? = nil
    @Published public private(set) var lastPresentationError: NSError? = nil
    @Published public private(set) var lastLoadAdUnitID: String? = nil
    @Published public private(set) var umpRequestConsentSuccess: Bool? = nil
    @Published public private(set) var umpRequestConsentError: NSError? = nil
    @Published public private(set) var umpLoadAndPresentCompleted: Bool? = nil
    @Published public private(set) var umpLoadAndPresentError: NSError? = nil
    
    public var canRequestAds: Bool {
        UMPConsentInformation.sharedInstance.canRequestAds
    }
    
    // MARK: - Private Properties
    
    private var rewardedAd: GADRewardedAd?
    private var rewardEarnedInCurrentSession: Bool = false
    private var currentRewardCallback: (() -> Void)?
    private var currentDismissCallback: (() -> Void)?
    private var currentErrorCallback: ((Error) -> Void)?
    private var cancellables = Set<AnyCancellable>()
    
    private override init() {
        super.init()
        let initialCanRequest = UMPConsentInformation.sharedInstance.canRequestAds
        self.isPrivacyConsentGathered = initialCanRequest
        setupLifecycleObservers()
        print("[AdMob] Initialized RewardedAdManager. Current Environment: \(currentEnvironment.rawValue), canRequestAds: \(initialCanRequest)")
    }
    
    // MARK: - Lifecycle Observers (Foreground Ad Cache Refresh)
    
    private func setupLifecycleObservers() {
        NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.handleAppWillEnterForeground()
            }
            .store(in: &cancellables)
    }
    
    /// Handles app returning to foreground: validates consent state and preloads rewarded ad if cache is empty
    public func handleAppWillEnterForeground() {
        print("[AdMob Lifecycle] App entered foreground. Checking ad cache and consent status...")
        let canRequest = UMPConsentInformation.sharedInstance.canRequestAds
        self.isPrivacyConsentGathered = canRequest
        
        guard canRequest else {
            print("[AdMob Lifecycle] canRequestAds is false. Refreshing consent in background...")
            gatherPrivacyConsent()
            return
        }
        
        if !isSDKInitialized {
            print("[AdMob Lifecycle] Mobile Ads SDK not initialized. Starting SDK...")
            initializeMobileAdsSDK()
            return
        }
        
        if rewardedAd == nil && !isAdLoading {
            print("[AdMob Lifecycle] Rewarded ad cache empty in foreground. Preloading rewarded ad...")
            loadRewardedAd()
        } else {
            print("[AdMob Lifecycle] Rewarded ad cache valid or loading. (isAdLoaded: \(isAdLoaded), isAdLoading: \(isAdLoading))")
        }
    }
    
    // MARK: - SDK Initialization & UMP Privacy Consent
    
    /// Initializes Google Mobile Ads SDK and initiates UMP consent flow if required.
    public func startSDK(from viewController: UIViewController? = nil) {
        // 1. Initial check: If consent was already gathered in a previous session or allowed,
        // start SDK immediately without blocking on network consent update.
        let initialCanRequest = UMPConsentInformation.sharedInstance.canRequestAds
        self.isPrivacyConsentGathered = initialCanRequest
        
        if initialCanRequest {
            self.initializeMobileAdsSDK()
        }
        
        // 2. Request updated consent information from Google UMP
        gatherPrivacyConsent(from: viewController) { [weak self] canRequest in
            guard let self = self else { return }
            if canRequest {
                self.initializeMobileAdsSDK()
            } else {
                print("[AdMob UMP] Consent pending or not granted. Ads will not be requested.")
            }
        }
    }
    
    /// Gathers privacy consent using Google User Messaging Platform (UMP) SDK.
    public func gatherPrivacyConsent(from viewController: UIViewController? = nil, completion: ((Bool) -> Void)? = nil) {
        let parameters = UMPRequestParameters()
        parameters.tagForUnderAgeOfConsent = false
        
        #if DEBUG
        let debugSettings = UMPDebugSettings()
        // Register test device if needed for local testing:
        // debugSettings.testDeviceIdentifiers = ["7A1C5D3A-27FA-439C-A3EE-1FEE77D4DD5F"]
        // debugSettings.geography = .EEA // Uncomment to simulate EEA region during GDPR testing
        parameters.debugSettings = debugSettings
        #endif
        
        adStatus = .checkingConsent
        print("[AdMob UMP] Requesting consent information update...")
        UMPConsentInformation.sharedInstance.requestConsentInfoUpdate(with: parameters) { [weak self] requestConsentError in
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                
                if let error = requestConsentError as NSError? {
                    self.umpRequestConsentSuccess = false
                    self.umpRequestConsentError = error
                    self.lastErrorCode = error.code
                    self.lastErrorDomain = error.domain
                    self.lastErrorMessage = "UMP Consent Update Error: [\(error.domain) Code \(error.code)] \(error.localizedDescription)"
                    print("[AdMob UMP Error] Consent update failed: [\(error.domain) Code \(error.code)] \(error.localizedDescription)")
                    
                    // Requirement 4: 若更新發生錯誤，也要依 UMP 保存的上一個工作階段狀態重新判斷，不能一律假定 false，也不能強制 true
                    let canRequest = UMPConsentInformation.sharedInstance.canRequestAds
                    self.isPrivacyConsentGathered = canRequest
                    print("[AdMob UMP] Fallback to cached UMP state after error. canRequestAds: \(canRequest)")
                    
                    if canRequest {
                        self.adStatus = self.isAdLoaded ? .ready : .idle
                    } else {
                        self.adStatus = .consentRequiredNotGranted(reason: error.localizedDescription)
                    }
                    completion?(canRequest)
                    return
                }
                
                self.umpRequestConsentSuccess = true
                self.umpRequestConsentError = nil
                
                let presenter = viewController ?? Self.resolveTopViewController()
                guard let presentingVC = presenter else {
                    let canRequest = UMPConsentInformation.sharedInstance.canRequestAds
                    self.isPrivacyConsentGathered = canRequest
                    print("[AdMob UMP] No active view controller found for form. canRequestAds: \(canRequest)")
                    if canRequest {
                        self.adStatus = self.isAdLoaded ? .ready : .idle
                    } else {
                        self.adStatus = .consentRequiredNotGranted(reason: "No active presenter for consent form")
                    }
                    completion?(canRequest)
                    return
                }
                
                UMPConsentForm.loadAndPresentIfRequired(from: presentingVC) { [weak self] loadAndPresentError in
                    Task { @MainActor [weak self] in
                        guard let self = self else { return }
                        if let error = loadAndPresentError as NSError? {
                            self.umpLoadAndPresentCompleted = false
                            self.umpLoadAndPresentError = error
                            self.lastErrorCode = error.code
                            self.lastErrorDomain = error.domain
                            self.lastErrorMessage = "UMP Presentation Error: [\(error.domain) Code \(error.code)] \(error.localizedDescription)"
                            print("[AdMob UMP Error] Consent form presentation error: [\(error.domain) Code \(error.code)] \(error.localizedDescription)")
                        } else {
                            self.umpLoadAndPresentCompleted = true
                            self.umpLoadAndPresentError = nil
                        }
                        
                        let canRequest = UMPConsentInformation.sharedInstance.canRequestAds
                        self.isPrivacyConsentGathered = canRequest
                        print("[AdMob UMP] Consent flow finished. canRequestAds: \(canRequest), consentStatus: \(UMPConsentInformation.sharedInstance.consentStatus.rawValue)")
                        
                        if canRequest {
                            self.adStatus = self.isAdLoaded ? .ready : .idle
                        } else {
                            self.adStatus = .consentRequiredNotGranted(reason: "User did not grant consent")
                        }
                        completion?(canRequest)
                    }
                }
            }
        }
    }
    
    /// Starts the Google Mobile Ads SDK and pre-loads a rewarded ad if permitted by UMP.
    public func initializeMobileAdsSDK() {
        guard UMPConsentInformation.sharedInstance.canRequestAds else {
            print("[AdMob UMP] Cannot initialize SDK: UMP canRequestAds is false.")
            adStatus = .consentRequiredNotGranted(reason: "canRequestAds is false")
            return
        }
        guard !isSDKInitialized else {
            // Already initialized; if no ad is loaded or loading, preload one
            if rewardedAd == nil && !isAdLoading {
                loadRewardedAd()
            }
            return
        }
        
        adStatus = .initializingSDK
        print("[AdMob] Starting GADMobileAds in \(currentEnvironment.rawValue)...")
        GADMobileAds.sharedInstance().start { [weak self] status in
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                self.isSDKInitialized = true
                print("[AdMob] GADMobileAds initialized. Preloading rewarded ad immediately...")
                self.loadRewardedAd()
            }
        }
    }
    
    // MARK: - Privacy Options Form (GDPR / UMP Requirement)
    
    /// Indicates whether the user is in a geography (such as EEA/GDPR) that requires a privacy options entry in settings.
    public var isPrivacyOptionsRequired: Bool {
        UMPConsentInformation.sharedInstance.privacyOptionsRequirementStatus == .required
    }
    
    /// Presents the UMP Privacy Options Form to allow the user to review or change their consent settings.
    public func presentPrivacyOptionsForm(from viewController: UIViewController? = nil, completion: ((Error?) -> Void)? = nil) {
        let presenter = viewController ?? Self.resolveTopViewController()
        guard let presentingVC = presenter else {
            let error = NSError(
                domain: "com.andy.myai.FieldDogWater.AdMob",
                code: -2,
                userInfo: [NSLocalizedDescriptionKey: "No active view controller found to present privacy options."]
            )
            print("[AdMob UMP Error] presentPrivacyOptionsForm failed: no active presenting UIViewController.")
            completion?(error)
            return
        }
        
        print("[AdMob UMP] Presenting privacy options form...")
        UMPConsentForm.presentPrivacyOptionsForm(from: presentingVC) { [weak self] error in
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                if let error = error as NSError? {
                    self.lastErrorCode = error.code
                    self.lastErrorDomain = error.domain
                    self.lastErrorMessage = "Privacy Options Error: [\(error.domain) Code \(error.code)] \(error.localizedDescription)"
                    print("[AdMob UMP Error] Privacy options form error: [\(error.domain) Code \(error.code)] \(error.localizedDescription)")
                } else {
                    let canRequest = UMPConsentInformation.sharedInstance.canRequestAds
                    self.isPrivacyConsentGathered = canRequest
                    print("[AdMob UMP] Privacy options updated. canRequestAds: \(canRequest), consentStatus: \(UMPConsentInformation.sharedInstance.consentStatus.rawValue)")
                    if canRequest && !self.isSDKInitialized {
                        self.initializeMobileAdsSDK()
                    }
                }
                completion?(error)
            }
        }
    }
    
    // MARK: - Ad Loading
    
    /// Loads a rewarded ad using the currently active ad unit ID (Test ID in debug/TestFlight, Production ID in App Store).
    public func loadRewardedAd(adUnitID: String? = nil, completion: ((Bool, Error?) -> Void)? = nil) {
        let canRequest = UMPConsentInformation.sharedInstance.canRequestAds
        self.isPrivacyConsentGathered = canRequest
        
        guard canRequest else {
            let error = NSError(
                domain: "com.andy.myai.FieldDogWater.AdMob",
                code: -10,
                userInfo: [NSLocalizedDescriptionKey: "Privacy consent is required before requesting ads (canRequestAds is false)."]
            )
            self.lastErrorCode = error.code
            self.lastErrorDomain = error.domain
            self.lastErrorMessage = error.localizedDescription
            self.adStatus = .consentRequiredNotGranted(reason: error.localizedDescription)
            print("[AdMob UMP] Blocked ad request: canRequestAds is false.")
            completion?(false, error)
            return
        }
        
        // Avoid duplicate concurrent loads
        guard !isAdLoading else {
            print("[AdMob] Rewarded ad is already loading, skipping duplicate request.")
            completion?(isAdLoaded, nil)
            return
        }
        
        // If ad is already loaded, reuse it
        if let _ = rewardedAd, isAdLoaded {
            print("[AdMob] Rewarded ad already loaded and cached, ready to show.")
            completion?(true, nil)
            return
        }
        
        let unitID = adUnitID ?? activeAdUnitID
        self.lastLoadAdUnitID = unitID
        self.isAdLoading = true
        self.adStatus = .loading
        self.lastErrorMessage = nil
        self.lastErrorCode = nil
        self.lastErrorDomain = nil
        print("[AdMob] Loading rewarded ad with Unit ID: \(unitID) (isTestMode: \(isTestMode))...")
        
        let request = GADRequest()
        GADRewardedAd.load(withAdUnitID: unitID, request: request) { [weak self] ad, error in
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                self.isAdLoading = false
                
                if let error = error as NSError? {
                    self.rewardedAd = nil
                    self.isAdLoaded = false
                    self.lastLoadError = error
                    self.lastErrorCode = error.code
                    self.lastErrorDomain = error.domain
                    self.lastErrorMessage = "[\(error.domain) Code \(error.code)] \(error.localizedDescription)"
                    self.adStatus = .failedToLoad(
                        errorDescription: error.localizedDescription,
                        domain: error.domain,
                        code: error.code
                    )
                    print("[AdMob Error] Failed to load rewarded ad: [\(error.domain) Code \(error.code)] \(error.localizedDescription)")
                    completion?(false, error)
                    return
                }
                
                self.rewardedAd = ad
                self.rewardedAd?.fullScreenContentDelegate = self
                self.isAdLoaded = true
                self.lastLoadError = nil
                self.lastErrorMessage = nil
                self.lastErrorCode = nil
                self.lastErrorDomain = nil
                self.adStatus = .ready
                print("[AdMob] Rewarded ad loaded and ready for presentation.")
                completion?(true, nil)
            }
        }
    }
    
    // MARK: - Ad Presentation
    
    /// Shows the rewarded ad from the specified or top-most UIViewController.
    /// Executes `onUserEarnedReward` only once upon legitimate reward completion.
    public func showRewardedAd(
        from viewController: UIViewController? = nil,
        onUserEarnedReward: @escaping () -> Void,
        onDismiss: (() -> Void)? = nil,
        onError: ((Error) -> Void)? = nil
    ) {
        // Case 1: Consent not granted
        guard UMPConsentInformation.sharedInstance.canRequestAds else {
            let error = NSError(
                domain: "com.andy.myai.FieldDogWater.AdMob",
                code: -10,
                userInfo: [NSLocalizedDescriptionKey: "隱私權同意尚未完成，無法請求廣告。"]
            )
            self.lastErrorCode = error.code
            self.lastErrorDomain = error.domain
            self.lastErrorMessage = error.localizedDescription
            self.adAlertAction = .checkConsent
            self.adNotReadyTitle = LocaleHelper.isEnglish ? "Privacy Consent Required" : "隱私權同意尚未完成"
            self.adNotReadyMessage = LocaleHelper.isEnglish
                ? "Privacy consent has not been granted yet. Please complete privacy consent to view ads."
                : "尚未完成隱私權同意授權，無法請求廣告。請點擊下方按鈕重新確認隱私設定。"
            self.showAdNotReadyAlert = true
            print("[AdMob Error] showRewardedAd blocked: canRequestAds is false.")
            onError?(error)
            return
        }
        
        // Case 2: Ad is currently loading
        if isAdLoading {
            let error = NSError(
                domain: "com.andy.myai.FieldDogWater.AdMob",
                code: -3,
                userInfo: [NSLocalizedDescriptionKey: "廣告正在載入中，請稍候。"]
            )
            self.lastErrorCode = error.code
            self.lastErrorDomain = error.domain
            self.lastErrorMessage = error.localizedDescription
            self.adAlertAction = .dismissOnly
            self.adNotReadyTitle = LocaleHelper.isEnglish ? "Ad Loading" : "廣告載入中"
            self.adNotReadyMessage = LocaleHelper.isEnglish
                ? "The rewarded ad is currently downloading. Please wait a few moments and try again."
                : "獎勵廣告正在下載準備中，請稍候幾秒再試。"
            self.showAdNotReadyAlert = true
            print("[AdMob Error] showRewardedAd failed: ad is currently loading.")
            onError?(error)
            return
        }
        
        // Case 3: Ad is nil / failed
        guard let ad = rewardedAd else {
            let loadErr = lastLoadError
            let domainStr = loadErr?.domain ?? "com.andy.myai.FieldDogWater.AdMob"
            let codeVal = loadErr?.code ?? -1
            let descStr = loadErr?.localizedDescription ?? "Rewarded ad is not ready yet."
            
            let error = NSError(
                domain: domainStr,
                code: codeVal,
                userInfo: [NSLocalizedDescriptionKey: descStr]
            )
            self.lastErrorCode = codeVal
            self.lastErrorDomain = domainStr
            self.lastErrorMessage = "[\(domainStr) Code \(codeVal)] \(descStr)"
            self.adAlertAction = .retryLoading
            self.adNotReadyTitle = LocaleHelper.isEnglish ? "Ad Not Ready" : "廣告尚未就緒"
            
            if let loadErr = loadErr {
                self.adNotReadyMessage = LocaleHelper.isEnglish
                    ? "Failed to load rewarded ad:\n[\(loadErr.domain) Code \(loadErr.code)]\n\(loadErr.localizedDescription)\n\nPlease tap Retry to load again."
                    : "獎勵廣告載入失敗：\n[\(loadErr.domain) Code \(loadErr.code)]\n\(loadErr.localizedDescription)\n\n請點擊「重試載入」重新載入。"
            } else {
                self.adNotReadyMessage = LocaleHelper.isEnglish
                    ? "The rewarded ad is still preparing. Please tap Retry to load an ad."
                    : "獎勵廣告尚未就緒，請點擊「重試載入」重新載入廣告。"
            }
            
            self.showAdNotReadyAlert = true
            print("[AdMob Error] showRewardedAd failed: rewarded ad is nil. [\(domainStr) Code \(codeVal)] \(descStr)")
            onError?(error)
            
            // Trigger load automatically
            loadRewardedAd()
            return
        }
        
        // Case 4: Presenting UIViewController resolution
        guard let presentingVC = viewController ?? Self.resolveTopViewController() else {
            let error = NSError(
                domain: "com.andy.myai.FieldDogWater.AdMob",
                code: -2,
                userInfo: [NSLocalizedDescriptionKey: "No active view controller found to present ad."]
            )
            self.lastErrorCode = error.code
            self.lastErrorDomain = error.domain
            self.lastErrorMessage = error.localizedDescription
            self.adAlertAction = .dismissOnly
            self.adNotReadyTitle = LocaleHelper.isEnglish ? "Display Error" : "播放錯誤"
            self.adNotReadyMessage = LocaleHelper.isEnglish
                ? "Unable to present ad: no active screen was found. Please try again."
                : "無法播放廣告：找不到可顯示畫面的視窗控制器，請稍候重試。"
            self.showAdNotReadyAlert = true
            print("[AdMob Error] showRewardedAd failed: no active presenting UIViewController.")
            onError?(error)
            return
        }
        
        self.rewardEarnedInCurrentSession = false
        self.currentRewardCallback = onUserEarnedReward
        self.currentDismissCallback = onDismiss
        self.currentErrorCallback = onError
        self.isShowingAd = true
        self.adStatus = .presenting
        
        print("[AdMob] Presenting rewarded ad (Environment: \(currentEnvironment.rawValue), UnitID: \(activeAdUnitID))...")
        ad.present(fromRootViewController: presentingVC) { [weak self] in
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                guard !self.rewardEarnedInCurrentSession else {
                    print("[AdMob Warning] Duplicate reward callback prevented.")
                    return
                }
                self.rewardEarnedInCurrentSession = true
                print("[AdMob] Valid user reward earned! Executing reward callback.")
                let callback = self.currentRewardCallback
                self.currentRewardCallback = nil
                callback?()
            }
        }
    }
    
    // MARK: - Testing Support
    
    /// Simulates successful reward completion for automated unit testing and simulator verification.
    public func simulateUserEarnedRewardForTesting(completion: @escaping () -> Void) {
        completion()
    }
    
    /// Resets consent information for GDPR testing.
    public func resetConsentForTesting() {
        UMPConsentInformation.sharedInstance.reset()
        isPrivacyConsentGathered = false
        adStatus = .consentRequiredNotGranted(reason: "Consent reset for testing")
        print("[AdMob UMP] Consent information reset.")
    }
    
    // MARK: - View Controller Resolution
    
    public func getTopViewController() -> UIViewController? {
        Self.resolveTopViewController()
    }
    
    public static func resolveTopViewController(from base: UIViewController? = nil) -> UIViewController? {
        var top = base
        if top == nil {
            let scenes = UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
            let activeScene = scenes.first(where: { $0.activationState == .foregroundActive })
                ?? scenes.first(where: { $0.activationState == .foregroundInactive })
                ?? scenes.first
            let windows = activeScene?.windows ?? []
            let keyWindow = windows.first(where: { $0.isKeyWindow }) ?? windows.first
            top = keyWindow?.rootViewController
        }
        
        while let presented = top?.presentedViewController, !presented.isBeingDismissed {
            top = presented
        }
        
        if let nav = top as? UINavigationController {
            return resolveTopViewController(from: nav.visibleViewController ?? nav.topViewController)
        }
        if let tab = top as? UITabBarController {
            return resolveTopViewController(from: tab.selectedViewController)
        }
        return top
    }
}

// MARK: - GADFullScreenContentDelegate

extension RewardedAdManager: GADFullScreenContentDelegate {
    public nonisolated func adDidRecordImpression(_ ad: GADFullScreenPresentingAd) {
        print("[AdMob] Rewarded ad recorded impression.")
    }
    
    public nonisolated func adDidRecordClick(_ ad: GADFullScreenPresentingAd) {
        print("[AdMob] Rewarded ad recorded user click.")
    }
    
    public nonisolated func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            let nsErr = error as NSError
            print("[AdMob Error] Ad failed to present: [\(nsErr.domain) Code \(nsErr.code)] \(nsErr.localizedDescription)")
            self.isShowingAd = false
            self.lastErrorCode = nsErr.code
            self.lastErrorDomain = nsErr.domain
            self.lastErrorMessage = nsErr.localizedDescription
            self.adStatus = .failedToLoad(errorDescription: nsErr.localizedDescription, domain: nsErr.domain, code: nsErr.code)
            self.currentErrorCallback?(error)
            self.currentErrorCallback = nil
            self.currentRewardCallback = nil
            self.rewardedAd = nil
            self.isAdLoaded = false
            // Preload next ad immediately
            self.loadRewardedAd()
        }
    }
    
    public nonisolated func adWillPresentFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            print("[AdMob] Ad will present full screen content.")
            self.isShowingAd = true
            self.adStatus = .presenting
        }
    }
    
    public nonisolated func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            print("[AdMob] Ad dismissed full screen content. Preloading next ad immediately...")
            self.isShowingAd = false
            self.rewardedAd = nil
            self.isAdLoaded = false
            self.adStatus = .idle
            self.currentDismissCallback?()
            self.currentDismissCallback = nil
            self.currentRewardCallback = nil
            
            // Automatically pre-load next rewarded ad so user is never stalled
            self.loadRewardedAd()
        }
    }
}
