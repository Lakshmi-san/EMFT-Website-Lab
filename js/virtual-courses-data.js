/* EMFT virtual training — every course listed on virtual-training.html.
   The body below must stay valid JSON: it is parsed by
   scripts/build-virtual-courses.py and read by the browser.

   Source of truth: the live course pages under
   https://emergingmarketft.com/virtual_training/courses/ (checked 21 Dec 2026).
   Nothing here is invented: where the live site gives no fee or dates, the
   field is null and the page says "on request" and flags it for EMFT.

   Field by field:
     id         short unique slug; becomes the row's anchor.
     start/end  YYYY-MM-DD for a scheduled cohort. Omit both for a course that
                is self-paced or whose dates are not yet announced.
     closes     optional, YYYY-MM-DD: last day the cohort is listed
                (registration deadline, or last day late joiners are taken).
                Without it a scheduled cohort is listed until the day before
                it starts. Self-paced and undated courses are always listed.
     selfpaced  true for e-learning that can be started at any time.
     seats      "open", "filling", "waitlist" or "full" (scheduled cohorts).
     fee        {"amount": n, "currency": "USD"} or null ("Fee on request").
     vat        "plus" (fee + VAT), "incl" (VAT included) or null — exactly as
                the live course page words it.
     pay        the course's registration link on EMFT's booking site
                (https://emergingmarketft.com/virtual_training/login/?cid=…).
                It forwards to EMFT's hosted checkout (Paymennt); card details
                never reach this website. null shows "Ask about dates".
     details    this site's page for the course.
     en/ar      tag, name, one-line summary and time/format line per language.

   AFTER EDITING, keep the pre-rendered lists in virtual-training.html in step:
       python3 scripts/build-virtual-courses.py
*/
window.EMFT_VIRTUAL_COURSES =
[
  {
    "id": "intro-fintech-dec-2026",
    "start": "2026-12-09",
    "end": "2027-01-20",
    "closes": "2027-01-20",
    "seats": "open",
    "fee": {"amount": 1250, "currency": "USD"},
    "vat": "plus",
    "pay": "https://emergingmarketft.com/virtual_training/login/?cid=9718&catid=fintech-saudi",
    "details": "course-fintech.html",
    "en": {
      "tag": "FinTech · with Hong Kong University",
      "name": "Introduction to FinTech Certificate Program",
      "summary": "Seven weeks of Hong Kong University e-learning and weekly live Zoom sessions with EMFT, ending with a pitch of your own FinTech solution. Taught in English.",
      "time": "One evening a week, 18:00–21:00 KSA time (Tuesday or Wednesday cohort)"
    },
    "ar": {
      "tag": "التقنية المالية · مع جامعة هونغ كونغ",
      "name": "برنامج شهادة مقدمة في التقنية المالية",
      "summary": "سبعة أسابيع من التعلّم الإلكتروني لجامعة هونغ كونغ وجلسات مباشرة أسبوعية عبر Zoom مع EMFT، تُختتم بعرض حل تقني مالي من تصميمك. يُقدَّم باللغة الإنجليزية.",
      "time": "مساء يوم واحد أسبوعياً، من 18:00 إلى 21:00 بتوقيت السعودية (مجموعة الثلاثاء أو الأربعاء)"
    }
  },
  {
    "id": "strategic-talent-leadership-jan-2027",
    "start": "2027-01-18",
    "end": "2027-01-22",
    "closes": "2026-12-18",
    "seats": "open",
    "fee": null,
    "vat": null,
    "pay": "https://emergingmarketft.com/virtual_training/register-now-5days/",
    "details": "course-strategic-talent-leadership.html",
    "en": {
      "tag": "Leadership · in person",
      "name": "Strategic Talent Leadership",
      "summary": "Five days for talent and HR leaders on designing, leading and measuring graduate and early-careers programs in financial institutions.",
      "time": "In person in London, five days (Monday to Friday)"
    },
    "ar": {
      "tag": "القيادة · حضورياً",
      "name": "القيادة الاستراتيجية للمواهب",
      "summary": "خمسة أيام لقادة المواهب والموارد البشرية حول تصميم برامج الخريجين وبدايات المسار المهني في المؤسسات المالية وقيادتها وقياس أثرها.",
      "time": "حضورياً في لندن، خمسة أيام (من الاثنين إلى الجمعة)"
    }
  },
  {
    "id": "cisi-uae-rules",
    "selfpaced": true,
    "fee": {"amount": 375, "currency": "USD"},
    "vat": "incl",
    "pay": "https://emergingmarketft.com/virtual_training/login/?cid=8399&catid=exam-prep",
    "details": "course-cisi-uae-rules.html",
    "en": {
      "tag": "CISI exam preparation",
      "name": "CISI UAE Financial Rules and Regulations",
      "summary": "E-learning for the CISI exam that the UAE Securities and Commodities Authority requires for many licensed roles: SCA regulation, licensed bodies, funds, markets and AML.",
      "time": "Self-paced e-learning, in English"
    },
    "ar": {
      "tag": "التحضير لامتحانات CISI",
      "name": "قواعد ولوائح القطاع المالي في الإمارات (CISI)",
      "summary": "تعلّم إلكتروني لامتحان CISI الذي تشترطه هيئة الأوراق المالية والسلع في الإمارات لكثير من الوظائف المرخّصة: تنظيم الهيئة والجهات المرخّصة والصناديق والأسواق ومكافحة غسل الأموال.",
      "time": "تعلّم إلكتروني ذاتي الإيقاع، باللغة الإنجليزية"
    }
  },
  {
    "id": "cisi-iisi",
    "selfpaced": true,
    "fee": {"amount": 376, "currency": "USD"},
    "vat": "incl",
    "pay": "https://emergingmarketft.com/virtual_training/login/?cid=7931&catid=exam-prep",
    "details": "course-cisi-iisi.html",
    "en": {
      "tag": "CISI exam preparation",
      "name": "CISI International Introduction to Securities and Investment",
      "summary": "E-learning for the foundation CISI exam: financial markets, equities, bonds, derivatives, funds and regulation from an international perspective. 50 questions, one hour, 70% to pass.",
      "time": "Self-paced e-learning, in English"
    },
    "ar": {
      "tag": "التحضير لامتحانات CISI",
      "name": "مقدمة دولية في الأوراق المالية والاستثمار (CISI)",
      "summary": "تعلّم إلكتروني للامتحان التأسيسي لـ CISI: الأسواق المالية والأسهم والسندات والمشتقات والصناديق والتنظيم من منظور دولي. 50 سؤالاً في ساعة واحدة، ودرجة النجاح 70%.",
      "time": "تعلّم إلكتروني ذاتي الإيقاع، باللغة الإنجليزية"
    }
  },
  {
    "id": "cisi-icwim",
    "selfpaced": true,
    "fee": {"amount": 475, "currency": "USD"},
    "vat": "incl",
    "pay": "https://emergingmarketft.com/virtual_training/login/?cid=7930&catid=exam-prep",
    "details": "course-cisi-icwim.html",
    "en": {
      "tag": "CISI exam preparation",
      "name": "CISI International Certificate in Wealth and Investment Management",
      "summary": "E-learning for the entry-level CISI qualification in private banking and wealth management: asset classes, funds, fiduciary duties, investment analysis and financial planning.",
      "time": "Self-paced e-learning, in English"
    },
    "ar": {
      "tag": "التحضير لامتحانات CISI",
      "name": "الشهادة الدولية في إدارة الثروات والاستثمار (CISI)",
      "summary": "تعلّم إلكتروني للمؤهل التأسيسي من CISI في الخدمات المصرفية الخاصة وإدارة الثروات: فئات الأصول والصناديق والواجبات الائتمانية والتحليل الاستثماري والتخطيط المالي.",
      "time": "تعلّم إلكتروني ذاتي الإيقاع، باللغة الإنجليزية"
    }
  },
  {
    "id": "cisi-risk",
    "selfpaced": true,
    "fee": {"amount": 475, "currency": "USD"},
    "vat": "incl",
    "pay": "https://emergingmarketft.com/virtual_training/login/?cid=8236&catid=exam-prep",
    "details": "course-cisi-risk.html",
    "en": {
      "tag": "CISI exam preparation",
      "name": "CISI Risk in Financial Services",
      "summary": "E-learning on the main risks a financial firm faces and how they are managed: operational, credit, market, liquidity, investment and model risk, with oversight and governance.",
      "time": "Self-paced e-learning, in English"
    },
    "ar": {
      "tag": "التحضير لامتحانات CISI",
      "name": "المخاطر في الخدمات المالية (CISI)",
      "summary": "تعلّم إلكتروني في المخاطر الرئيسية التي تواجهها المؤسسة المالية وكيفية إدارتها: المخاطر التشغيلية والائتمانية والسوقية ومخاطر السيولة والاستثمار والنماذج، مع الرقابة والحوكمة.",
      "time": "تعلّم إلكتروني ذاتي الإيقاع، باللغة الإنجليزية"
    }
  },
  {
    "id": "cisi-kuwait-cma",
    "fee": {"amount": 750, "currency": "USD"},
    "vat": "plus",
    "pay": null,
    "details": "course-cisi-kuwait-cma.html",
    "en": {
      "tag": "CISI exam preparation",
      "name": "CISI Kuwait CMA Rules and Regulations",
      "summary": "Preparation, with practice questions and mock exams, for the mandatory CISI exam for registered positions under Kuwait's Capital Markets Authority. 75 questions, 90 minutes, 70% to pass.",
      "time": "Exam preparation, in English"
    },
    "ar": {
      "tag": "التحضير لامتحانات CISI",
      "name": "قواعد ولوائح هيئة أسواق المال الكويتية (CISI)",
      "summary": "تحضير، مع أسئلة تدريبية وامتحانات تجريبية، لامتحان CISI الإلزامي للوظائف المسجّلة لدى هيئة أسواق المال في الكويت. 75 سؤالاً في 90 دقيقة، ودرجة النجاح 70%.",
      "time": "تحضير للامتحان، باللغة الإنجليزية"
    }
  },
  {
    "id": "ai-chatgpt",
    "fee": null,
    "vat": null,
    "pay": null,
    "details": "course-ai-chatgpt.html",
    "en": {
      "tag": "Digital transformation",
      "name": "AI and ChatGPT for Professionals",
      "summary": "Practical use of ChatGPT and other AI tools at work: prompt engineering, analysis and reporting, customer service, workflow automation, and the ethics and limits of AI."
    },
    "ar": {
      "tag": "التحول الرقمي",
      "name": "الذكاء الاصطناعي وChatGPT للمهنيين",
      "summary": "الاستخدام العملي لـ ChatGPT وأدوات الذكاء الاصطناعي الأخرى في العمل: هندسة الأوامر، والتحليل وإعداد التقارير، وخدمة العملاء، وأتمتة سير العمل، وأخلاقيات الذكاء الاصطناعي وحدوده."
    }
  },
  {
    "id": "esg-awareness",
    "fee": null,
    "vat": null,
    "pay": null,
    "details": "course-esg-awareness.html",
    "en": {
      "tag": "ESG",
      "name": "ESG Awareness",
      "summary": "What environmental, social and governance principles mean for a financial institution: opportunities in the Middle East, green and sustainable bonds, ESG ratings and ESG risk."
    },
    "ar": {
      "tag": "الحوكمة البيئية والاجتماعية",
      "name": "التوعية بمعايير الحوكمة البيئية والاجتماعية والمؤسسية",
      "summary": "ما تعنيه مبادئ الحوكمة البيئية والاجتماعية والمؤسسية لمؤسسة مالية: الفرص في الشرق الأوسط، والسندات الخضراء والمستدامة، وتصنيفات ESG، ومخاطرها."
    }
  },
  {
    "id": "negotiation",
    "fee": null,
    "vat": null,
    "pay": null,
    "details": "course-negotiation.html",
    "en": {
      "tag": "Professional skills",
      "name": "Advanced Negotiation Skills",
      "summary": "The stages of a negotiation, adapting your style, planning with a clear BATNA, sixteen tested strategies, ethics, and a full negotiation case study."
    },
    "ar": {
      "tag": "المهارات المهنية",
      "name": "مهارات التفاوض المتقدمة",
      "summary": "مراحل التفاوض، وتكييف أسلوبك، والتخطيط مع بديل واضح لأفضل اتفاق ممكن، وست عشرة استراتيجية مجرّبة، وأخلاقيات التفاوض، ودراسة حالة تفاوضية كاملة."
    }
  },
  {
    "id": "data-analysis",
    "fee": null,
    "vat": null,
    "pay": null,
    "details": "course-data-analysis.html",
    "en": {
      "tag": "Data",
      "name": "Data Analysis and Visualization in Excel",
      "summary": "Cleaning, analysing and presenting data in Microsoft Excel, and building a dashboard that answers a real business question, worked through one case from start to finish."
    },
    "ar": {
      "tag": "البيانات",
      "name": "تحليل البيانات وعرضها مرئياً في Excel",
      "summary": "تنظيف البيانات وتحليلها وعرضها في Microsoft Excel، وبناء لوحة معلومات تجيب عن سؤال عمل حقيقي، من خلال حالة واحدة من البداية إلى النهاية."
    }
  }
]
;
