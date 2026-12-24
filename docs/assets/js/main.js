(function () {
  "use strict";

  var TRANSLATIONS = {
    "zh-Hant": {
      pageTitle: "田園犬喝水提醒 App（FieldDogWater）｜每日飲水紀錄・喝水打卡・喝水習慣養成",
      metaDescription: "下載 FieldDogWater 田園犬喝水提醒 App（iPhone / Android）。讓可愛田園犬「大黃」與 57 隻台灣本土田園犬陪你記錄每日飲水量、定時喝水提醒與喝水打卡，內建 120 款飲品、21 個四季田園場景與飲水進度追蹤，免註冊帳號立即免費開始！",
      skipToContent: "跳至主要內容",
      brandSub: "田園犬喝水",
      navDownload: "立即下載",
      heroBadge: "iOS & Android 雙平台上線｜台灣本土田園犬喝水養成",
      heroTitle: "讓可愛田園犬「大黃」，<br>陪你養成每天喝水的好習慣",
      heroSubtitle: "結合每日飲水進度、個人化目標提醒與 57 隻台灣本土田園犬收集，免註冊帳號即可把補水變成療癒的田園日常。",
      iosLabel: "前往下載",
      androidLabel: "立即取得",
      heroHighlight: "基礎喝水紀錄與提醒免費使用，飲水資料與狗狗收藏存於本機。",
      terrariumGoal: "今日飲水進度 80%",
      terrariumScene: "🌾 晨光稻田",
      mascotCaption: "田園犬「大黃」陪你每天補水",
      featuresTitle: "專為養成喝水習慣打造的四大核心功能",
      featuresSubtitle: "將每日補水化為看得見的田園成長，結合精準追蹤與溫暖陪伴",
      feat1Title: "每日進度、目標與定時提醒",
      feat1Desc: "依體重與活動量計算個人化每日飲水目標，支援 120 款飲品補水係數與本機定時喝水提醒。",
      feat2Title: "57 隻田園犬互動與收藏",
      feat2Desc: "收錄大黃、小黑、小白等 56 隻台灣本土田園犬與 1 隻 3D 柯基小福，隨喝水進度展現動畫與語音互動。",
      feat3Title: "21 個四季田園成長場景",
      feat3Desc: "每次喝水都會灌溉田野作物，隨著累積進度解鎖晨光稻田、金黃麥浪與茶山竹林等 21 處田園風光。",
      feat4Title: "歷史月曆、補打卡與統計",
      feat4Desc: "提供月曆歷史紀錄、單日編輯、補打卡功能與多週期飲水趨勢圖表，掌握每天達標與連續打卡紀錄。",
      screenshotsTitle: "實際 App 畫面一覽",
      screenshotsSubtitle: "真實 Android 實機介面截圖：每日飲水進度、田園犬圖鑑與飲水統計分析",
      screen1Cap: "每日飲水進度與大黃陪伴主頁",
      screen2Cap: "57 隻台灣本土田園犬圖鑑",
      screen3Cap: "飲水統計趨勢與連續達標紀錄",
      ctaTitle: "立即下載，和「大黃」一起喝出健康節奏",
      ctaDesc: "支援 iOS 與 Android 雙平台，免註冊帳號即可開始紀錄每日第一杯水。",
      faqTitle: "常見問題",
      faq1Q: "App 可以免費使用嗎？免費版與 PRO 有什麼差別？",
      faq1A: "基礎每日飲水紀錄、定時喝水提醒、6 款免費飲品、2 個免費田園場景與每月 1 次歷史補打卡皆可免費使用。升級 PRO（提供 Lifetime 一次買斷與年費訂閱方案）可解鎖全部 57 隻狗狗圖鑑、21 個四季田園場景、120 款飲品資料庫、自訂飲品與進階統計分析。",
      faq2Q: "需要註冊帳號嗎？我的飲水紀錄會存在哪裡？",
      faq2A: "無需註冊或登入帳號，開發者不營運雲端資料庫，您的飲水紀錄、個人設定與狗狗收藏皆儲存於手機本機。App 內整合 Google AdMob 激勵式廣告與 Google UMP 隱私同意機制，以及 App Store / Google Play 內購服務，相關網路處理皆依其 SDK 規範執行。",
      faq3Q: "App 內有多少狗狗、場景與飲品可以體驗？",
      faq3A: "目前雙平台版本收錄 57 隻狗狗（56 隻台灣本土田園犬與 1 隻 3D 柯基小福）、21 個四季田園場景，以及 120 款內建飲品資料庫（含補水係數計算），並支援自訂專屬飲品。",
      faq4Q: "支援哪些裝置平台？",
      faq4A: "FieldDogWater 同時提供 iOS（App Store）與 Android（Google Play）官方版本，支援手機與平板裝置下載使用。",
      footerSupportTitle: "支援與法務資訊",
      footerPrivacy: "隱私權政策",
      footerSupportCenter: "技術支援中心",
      footerContact: "聯絡我們",
      footerFeedback: "意見回饋與建議",
      footerCopy: "© 2026 FieldDogWater. All rights reserved.",
      hintIos: "偵測到 iOS 裝置，推薦使用 App Store 下載。",
      hintAndroid: "偵測到 Android 裝置，推薦使用 Google Play 下載。",
      hintDesktop: "支援 iPhone、iPad 與 Android 裝置下載。"
    },
    "en": {
      pageTitle: "FieldDogWater — Daily Hydration Tracker & 57 Countryside Dogs | Official Download",
      metaDescription: "Download FieldDogWater for iOS and Android. Build a daily hydration habit with Dahuang and 57 countryside dogs, 120 drinks, 21 seasonal fields, local reminders, and stats.",
      skipToContent: "Skip to main content",
      brandSub: "Countryside Dog Hydration",
      navDownload: "Download",
      heroBadge: "iOS & Android｜Countryside Dog Hydration Tracker",
      heroTitle: "Build a Daily Hydration Habit<br>with Dahuang the Countryside Dog",
      heroSubtitle: "Track daily water progress, set personalized local reminders, and collect 57 Taiwanese countryside dogs—no account required.",
      iosLabel: "Download on the",
      androidLabel: "GET IT ON",
      heroHighlight: "Free daily tracking & reminders with local-first storage on your device.",
      terrariumGoal: "Daily Hydration 80%",
      terrariumScene: "🌾 Morning Paddy",
      mascotCaption: "Hydrate every day with Dahuang",
      featuresTitle: "Four Core Features Built for Daily Hydration",
      featuresSubtitle: "Turn every glass of water into visible countryside growth and warm companionship",
      feat1Title: "Daily Progress, Goals & Reminders",
      feat1Desc: "Calculate personalized daily goals by weight and activity, track 120 drinks with hydration ratios, and set local reminders.",
      feat2Title: "57 Countryside Dog Companions",
      feat2Desc: "Collect 56 Taiwanese countryside dogs plus 3D Corgi Xiao Fu, featuring animated mood reactions and voice lines.",
      feat3Title: "21 Seasonal Countryside Fields",
      feat3Desc: "Every drink nurtures your crops—unlock 21 scenic fields including morning paddies, golden wheat, and tea mountains.",
      feat4Title: "Calendar History & Hydration Stats",
      feat4Desc: "Review calendar logs, edit entries, use retroactive check-ins, and track streaks and multi-day hydration trends.",
      screenshotsTitle: "Inside the FieldDogWater App",
      screenshotsSubtitle: "Real Android app screenshots: daily hydration tracker, dog collection, and statistics",
      screen1Cap: "Daily Hydration Progress & Dahuang",
      screen2Cap: "57 Countryside Dog Collection",
      screen3Cap: "Hydration Statistics & Streaks",
      ctaTitle: "Download Now & Hydrate with Dahuang",
      ctaDesc: "Available on iOS and Android—log your first glass today with no sign-up required.",
      faqTitle: "Frequently Asked Questions",
      faq1Q: "Is the app free? What is the difference between Free and PRO?",
      faq1A: "Daily hydration tracking, local reminders, 6 free drinks, 2 free fields, and 1 monthly retroactive log are free. Upgrading to PRO (Lifetime one-time purchase or Annual subscription) unlocks all 57 dogs, 21 seasonal fields, 120 drinks, custom drinks, and advanced stats.",
      faq2Q: "Do I need an account? Where is my hydration data stored?",
      faq2A: "No account or login is required, and there is no developer-hosted cloud database—your hydration logs and dog collection stay locally on your device. The app integrates Google AdMob rewarded ads with Google UMP consent controls, plus App Store / Google Play billing.",
      faq3Q: "How many dogs, fields, and drinks are included?",
      faq3A: "Both iOS and Android versions include 57 dogs (56 Taiwanese countryside dogs plus 1 3D collectible Corgi), 21 seasonal countryside fields, and a 120-drink catalog with hydration ratios, plus custom drink support.",
      faq4Q: "Which platforms are supported?",
      faq4A: "FieldDogWater is officially available on both iOS (App Store) and Android (Google Play) for phones and tablets.",
      footerSupportTitle: "Support & Legal",
      footerPrivacy: "Privacy Policy",
      footerSupportCenter: "Support Center",
      footerContact: "Contact Us",
      footerFeedback: "Feedback & Suggestions",
      footerCopy: "© 2026 FieldDogWater. All rights reserved.",
      hintIos: "iOS device detected — App Store is highlighted for you.",
      hintAndroid: "Android device detected — Google Play is highlighted for you.",
      hintDesktop: "Available for iPhone, iPad, and Android devices."
    }
  };

  function detectPlatform() {
    var ua = navigator.userAgent || "";
    if (/iPad|iPhone|iPod/i.test(ua)) {
      return "ios";
    }
    if (/Android/i.test(ua)) {
      return "android";
    }
    return "desktop";
  }

  function getInitialLang() {
    var params = new URLSearchParams(window.location.search);
    var urlLang = params.get("lang");
    if (urlLang === "en") {
      return "en";
    }
    if (urlLang === "zh" || urlLang === "zh-Hant") {
      return "zh-Hant";
    }
    try {
      var saved = window.localStorage.getItem("fielddogwater_lang");
      if (saved === "en" || saved === "zh-Hant") {
        return saved;
      }
    } catch (e) {
      // Ignore storage access errors
    }
    return "zh-Hant";
  }

  function updatePlatformHint(lang, platform) {
    var hintEl = document.getElementById("device-hint");
    var dict = TRANSLATIONS[lang];
    if (!hintEl || !dict) {
      return;
    }

    if (platform === "ios") {
      hintEl.textContent = dict.hintIos;
    } else if (platform === "android") {
      hintEl.textContent = dict.hintAndroid;
    } else {
      hintEl.textContent = dict.hintDesktop;
    }

    var buttons = document.querySelectorAll(".store-btn[data-platform]");
    buttons.forEach(function (btn) {
      var isMatch = btn.getAttribute("data-platform") === platform;
      btn.classList.toggle("is-recommended", isMatch);
    });
  }

  function applyLanguage(lang, platform) {
    var dict = TRANSLATIONS[lang] || TRANSLATIONS["zh-Hant"];
    document.documentElement.lang = lang;
    document.title = dict.pageTitle;

    var metaDesc = document.querySelector('meta[name="description"]');
    if (metaDesc) {
      metaDesc.setAttribute("content", dict.metaDescription);
    }

    var nodes = document.querySelectorAll("[data-i18n]");
    nodes.forEach(function (el) {
      var key = el.getAttribute("data-i18n");
      if (dict[key] === undefined) {
        return;
      }
      if (key === "heroTitle") {
        el.innerHTML = dict[key];
      } else {
        el.textContent = dict[key];
      }
    });

    var labels = document.querySelectorAll("[data-lang-label]");
    labels.forEach(function (el) {
      el.classList.toggle("is-active", el.getAttribute("data-lang-label") === lang);
    });

    updatePlatformHint(lang, platform);

    try {
      window.localStorage.setItem("fielddogwater_lang", lang);
    } catch (e) {
      // Ignore storage access errors
    }
  }

  document.addEventListener("DOMContentLoaded", function () {
    var currentLang = getInitialLang();
    var platform = detectPlatform();

    applyLanguage(currentLang, platform);

    var toggleBtn = document.getElementById("lang-toggle");
    if (toggleBtn) {
      toggleBtn.addEventListener("click", function () {
        currentLang = currentLang === "zh-Hant" ? "en" : "zh-Hant";
        applyLanguage(currentLang, platform);
      });
    }
  });
})();
