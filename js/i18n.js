/* EMFT — site-wide English/Arabic toggle.
   Owns the header, footer and consent-banner strings, the document's lang/dir,
   the toggle button and the stored preference. Pages with their own copy (the
   program catalog) keep their own dictionary and listen for `emft:langchange`.

   Every translator pass is guarded on the key existing, so an element whose
   string has not been translated yet keeps its English text rather than
   blanking out. */
(function () {
  'use strict';

  var STORE = 'emft-lang';

  var CHROME = {
    en: {
      dir: 'ltr', lang: 'en', langLabel: 'العربية',
      navSolutions: 'Solutions', navPrograms: 'Programs', navCases: 'Case Studies',
      navAbout: 'About', navPortal: 'Learning Portal', navContact: 'Contact',
      navCoaching: 'Coaching &amp; Technical Mentoring', navAssessments: 'Assessments',
      navSpeakers: 'Keynote Speakers', navDigital: 'Digital Learning', navServices: 'Services',
      navVirtual: 'Virtual Courses',
      footCompany: 'Company', footOffices: 'Offices', footSoon: 'Opening soon',
      footLondon: 'London, United Kingdom', footDubai: 'Dubai, United Arab Emirates', footAbuDhabi: 'Abu Dhabi, United Arab Emirates', footRiyadh: 'Riyadh, Saudi Arabia', footSingapore: 'Singapore',
      skipLink: 'Skip to main content', navPrimary: 'Primary', footNavSolutions: 'Footer — solutions', footNavCompany: 'Footer — company', footNavContact: 'Footer — contact', logoHome: 'EMFT — Emerging Market Financial Training, home', cookieRegion: 'Privacy notice', footRights: 'All rights reserved.',
      footPrivacy: 'Privacy Policy', footTerms: 'Terms of Use',
      footBlurb: 'Practitioner-led training, assessment and coaching for financial institutions, government entities and corporates.',
      cookieText: "This site stores your language choice and this notice's dismissal in your browser. Nothing is shared with advertisers.",
      cookieOk: 'Got it', cookieMore: 'Read more',
      chatLaunch: 'Chat with us', chatTitle: 'Start a live chat?',
      chatBody: 'Chat is provided by Crisp. Starting it loads Crisp\u2019s software and stores a small cookie so the conversation can continue if you move between pages. Nothing loads until you choose to.',
      chatStart: 'Start chat', chatLater: 'Not now',
      // Redesign (site.css pages) — header and footer.
      nOrgs: 'For organisations', nCorporate: 'Corporate training', nCorporateD: 'Programs designed around your institution',
      nCoaching: 'Coaching and mentoring', nCoachingD: 'One-to-one development for leaders and specialists',
      nAssess: 'Assessments', nAssessD: 'Find out where capability stands before you train',
      nSpeakers: 'Keynote speakers', nSpeakersD: 'Practitioners for conferences and leadership events',
      nCases: 'Case studies', nCasesD: 'How we have worked with clients',
      nCatalog: 'Program catalog', nQuals: 'Qualifications', nVirtual: 'Virtual training',
      nDigital: 'Digital learning', nDigitalD: 'E-learning, learning platforms and live online delivery',
      nPortal: 'Learning Portal', nPortalD: 'Sign in to your courses',
      nAbout: 'About EMFT', nContact: 'Talk to us', nMenu: 'Menu',
      fBlurb: 'EMFT designs and delivers learning for banks, central banks, regulators, sovereign wealth funds and the wider financial sector. Every program starts with a conversation about what your people need to do differently.',
      fOrgs: 'For organisations', fPros: 'For professionals', fCompany: 'EMFT', fOffices: 'Offices',
      mp_ny: 'New York', mp_ld: 'London', mp_ca: 'Cairo', mp_gulf: 'The Gulf', mp_in: 'Mumbai · Pune', mp_sh: 'Shanghai', mp_sg: 'Singapore', mp_gl: 'Riyadh · Jeddah · Kuwait · Manama · Doha · Abu Dhabi · Dubai · Muscat', ex_q: 'questions', ex_m: 'minutes', ex_p: 'to pass', tk_a: 'Subjects we teach', tk_1: 'Credit and lending', tk_2: 'Capital markets', tk_3: 'Risk and compliance', tk_4: 'AI and data', tk_5: 'Islamic finance', tk_6: 'FinTech', tk_7: 'CFA and CISI exams', tk_8: 'Asset and wealth management', tk_9: 'Leadership', tk_10: 'Cybersecurity', tk_11: 'Graduate programs', tk_12: 'ESG', 
      fRegTerms: 'Course booking terms', fContactUs: 'Contact us'
    },
    ar: {
      dir: 'rtl', lang: 'ar', langLabel: 'English',
      navSolutions: 'الحلول', navPrograms: 'البرامج', navCases: 'دراسات الحالة',
      navAbout: 'عن الشركة', navPortal: 'منصة التعلّم', navContact: 'تواصل معنا',
      navCoaching: 'الإرشاد والتوجيه الفني', navAssessments: 'التقييمات',
      navSpeakers: 'المتحدثون الرئيسيون', navDigital: 'التعلّم الرقمي', navServices: 'الخدمات',
      navVirtual: 'الدورات الافتراضية',
      footCompany: 'الشركة', footOffices: 'المكاتب', footSoon: 'يُفتتح قريباً',
      footLondon: 'لندن، المملكة المتحدة', footDubai: 'دبي، الإمارات العربية المتحدة', footAbuDhabi: 'أبوظبي، الإمارات العربية المتحدة', footRiyadh: 'الرياض، المملكة العربية السعودية', footSingapore: 'سنغافورة',
      skipLink: 'انتقل إلى المحتوى الرئيسي', navPrimary: 'التنقل الرئيسي', footNavSolutions: 'تذييل الصفحة — الحلول', footNavCompany: 'تذييل الصفحة — الشركة', footNavContact: 'تذييل الصفحة — التواصل', logoHome: 'EMFT — التدريب المالي للأسواق الناشئة، الصفحة الرئيسية', cookieRegion: 'إشعار الخصوصية', footRights: 'جميع الحقوق محفوظة.',
      footPrivacy: 'سياسة الخصوصية', footTerms: 'شروط الاستخدام',
      footBlurb: 'تدريب وتقييم وإرشاد يقدّمه ممارسون للمؤسسات المالية والجهات الحكومية والشركات.',
      cookieText: 'يحفظ هذا الموقع اختيارك للغة وإغلاقك لهذا الإشعار في متصفحك. لا تتم مشاركة أي بيانات مع المعلنين.',
      cookieOk: 'حسناً', cookieMore: 'اقرأ المزيد',
      chatLaunch: 'تحدث معنا', chatTitle: 'هل تريد بدء محادثة مباشرة؟',
      chatBody: 'تُقدَّم المحادثة عبر خدمة Crisp. وبدؤها يحمّل برنامج Crisp ويخزّن ملف تعريف ارتباط صغيراً لتستمر المحادثة عند تنقّلك بين الصفحات. ولا يُحمَّل أي شيء حتى تختار ذلك.',
      chatStart: 'ابدأ المحادثة', chatLater: 'ليس الآن',
      nOrgs: 'للمؤسسات', nCorporate: 'التدريب المؤسسي', nCorporateD: 'برامج مصمَّمة حول مؤسستك',
      nCoaching: 'الإرشاد والتوجيه', nCoachingD: 'تطوير فردي للقادة والمتخصصين',
      nAssess: 'التقييمات', nAssessD: 'اعرف مستوى القدرات قبل أن تبدأ التدريب',
      nSpeakers: 'المتحدثون الرئيسيون', nSpeakersD: 'ممارسون للمؤتمرات وفعاليات القيادة',
      nCases: 'دراسات الحالة', nCasesD: 'كيف عملنا مع عملائنا',
      nCatalog: 'دليل البرامج', nQuals: 'الشهادات المهنية', nVirtual: 'التدريب الافتراضي',
      nDigital: 'التعلّم الرقمي', nDigitalD: 'التعلّم الإلكتروني ومنصات التعلّم والتدريب المباشر عبر الإنترنت',
      nPortal: 'منصة التعلّم', nPortalD: 'سجّل الدخول إلى دوراتك',
      nAbout: 'عن EMFT', nContact: 'تحدّث إلينا', nMenu: 'القائمة',
      fBlurb: 'تصمّم EMFT برامج التعلّم وتقدّمها للمصارف والبنوك المركزية والجهات الرقابية وصناديق الثروة السيادية والقطاع المالي عموماً. ويبدأ كل برنامج بحوار حول ما يحتاج موظفوك إلى فعله بشكل مختلف.',
      fOrgs: 'للمؤسسات', fPros: 'للمهنيين', fCompany: 'EMFT', fOffices: 'المكاتب',
      mp_ny: 'نيويورك', mp_ld: 'لندن', mp_ca: 'القاهرة', mp_gulf: 'الخليج', mp_in: 'مومباي · بونه', mp_sh: 'شنغهاي', mp_sg: 'سنغافورة', mp_gl: 'الرياض · جدة · الكويت · المنامة · الدوحة · أبوظبي · دبي · مسقط', ex_q: 'سؤالاً', ex_m: 'دقيقة', ex_p: 'للنجاح', tk_a: 'مواضيع ندرّسها', tk_1: 'الائتمان والإقراض', tk_2: 'أسواق رأس المال', tk_3: 'المخاطر والامتثال', tk_4: 'الذكاء الاصطناعي والبيانات', tk_5: 'التمويل الإسلامي', tk_6: 'التقنية المالية', tk_7: 'امتحانات CFA وCISI', tk_8: 'إدارة الأصول والثروات', tk_9: 'القيادة', tk_10: 'الأمن السيبراني', tk_11: 'برامج الخريجين', tk_12: 'الاستدامة', 
      fRegTerms: 'شروط حجز الدورات', fContactUs: 'تواصل معنا'
    }
  };

  var dicts = [CHROME];
  var lang = 'en';

  try {
    var saved = window.localStorage.getItem(STORE);
    if (saved === 'ar' || saved === 'en') lang = saved;
  } catch (e) { /* private mode — fall back to English */ }

  var lookup = function (key) {
    for (var i = dicts.length - 1; i >= 0; i--) {
      var v = dicts[i][lang] && dicts[i][lang][key];
      // An empty string means "not translated yet" — fall through so the
      // element keeps its English rather than blanking out.
      if (v) return v;
    }
    return undefined;
  };

  var apply = function () {
    var root = document.documentElement;
    root.setAttribute('lang', CHROME[lang].lang);
    root.setAttribute('dir', CHROME[lang].dir);

    document.querySelectorAll('[data-i18n]').forEach(function (el) {
      var value = lookup(el.getAttribute('data-i18n'));
      // Entities are written in the dictionary the way they appear in the
      // markup, so decode the handful that show up before assigning text.
      if (value !== undefined) el.textContent = value.replace(/&amp;/g, '&');
    });
    // Landmark and control labels that only exist as attributes.
    document.querySelectorAll('[data-i18n-aria]').forEach(function (el) {
      var value = lookup(el.getAttribute('data-i18n-aria'));
      if (value !== undefined) el.setAttribute('aria-label', value);
    });

    var toggle = document.getElementById('lang-toggle');
    if (toggle) {
      toggle.textContent = CHROME[lang].langLabel;
      toggle.setAttribute('lang', lang === 'en' ? 'ar' : 'en');
      toggle.setAttribute('aria-label', lang === 'en' ? 'التبديل إلى العربية' : 'Switch to English');
    }

    document.dispatchEvent(new CustomEvent('emft:langchange', { detail: { lang: lang } }));
  };

  window.EMFT_I18N = {
    get lang() { return lang; },
    register: function (dict) { dicts.push(dict); apply(); },
    // Pages give only their Arabic; the English of each key is read from the
    // page's own markup first, so it is written once, in the HTML.
    registerArabic: function (AR) {
      var EN = {};
      document.querySelectorAll('[data-i18n], [data-i18n-aria]').forEach(function (el) {
        var k = el.getAttribute('data-i18n');
        if (k && AR[k] && !(k in EN)) EN[k] = el.textContent;
        var a = el.getAttribute('data-i18n-aria');
        if (a && AR[a] && !(a in EN)) EN[a] = el.getAttribute('aria-label') || '';
      });
      dicts.push({ en: EN, ar: AR });
      apply();
    },
    apply: apply,
    // For page scripts that build elements from data rather than from markup,
    // so a label they insert is translated the same way a [data-i18n] one is.
    lookup: lookup,
    set: function (next) {
      if (next !== 'en' && next !== 'ar') return;
      lang = next;
      try { window.localStorage.setItem(STORE, lang); } catch (e) { /* ignore */ }
      apply();
    }
  };

  document.addEventListener('click', function (event) {
    if (!event.target.closest('#lang-toggle')) return;
    window.EMFT_I18N.set(lang === 'en' ? 'ar' : 'en');
  });

  apply();
})();
