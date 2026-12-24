/**
 * FieldDogWater Official Support & Legal Portal
 * Client-side Language Switcher & Interactive Helpers
 */

function setLanguage(lang) {
  const targetLang = (lang === 'en') ? 'en' : 'zh-Hant';
  document.documentElement.setAttribute('lang', targetLang);
  
  try {
    localStorage.setItem('fdw_preferred_lang', targetLang);
  } catch (e) {
    // LocalStorage might be restricted in private browsing
  }

  // Update switcher buttons
  const buttons = document.querySelectorAll('.lang-btn');
  buttons.forEach(btn => {
    const isCurrent = btn.getAttribute('data-lang') === targetLang;
    btn.classList.toggle('active', isCurrent);
    btn.setAttribute('aria-pressed', isCurrent ? 'true' : 'false');
  });

  // Update dynamic page title
  const titleEl = document.querySelector('title');
  if (titleEl) {
    if (targetLang === 'en' && titleEl.dataset.titleEn) {
      document.title = titleEl.dataset.titleEn;
    } else if (targetLang !== 'en' && titleEl.dataset.titleZh) {
      document.title = titleEl.dataset.titleZh;
    }
  }
}

// Immediate execution to detect preference
(function initAppLanguage() {
  let activeLang = 'zh-Hant';
  
  try {
    const params = new URLSearchParams(window.location.search);
    const queryLang = params.get('lang');
    const storedLang = localStorage.getItem('fdw_preferred_lang');
    
    if (queryLang === 'en' || queryLang === 'zh-Hant' || queryLang === 'zh') {
      activeLang = queryLang === 'en' ? 'en' : 'zh-Hant';
    } else if (storedLang === 'en' || storedLang === 'zh-Hant') {
      activeLang = storedLang;
    } else {
      const navLang = navigator.language || navigator.userLanguage || '';
      if (!navLang.toLowerCase().startsWith('zh')) {
        activeLang = 'en';
      }
    }
  } catch (e) {}

  setLanguage(activeLang);
})();
