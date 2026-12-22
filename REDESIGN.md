# EMFT website redesign — audit, plan and house rules

Working copy: this repository (the design lab). Nothing here reaches the main
preview (Ouroborros/EMFT-Website) until it is approved and copied across.

---

## 1. Audit of the current site (December 2026)

### What works and is kept
- Navigation is simple and friendly; the bilingual EN/AR switch, the enquiry
  form (PHP handler + mailto fallback), the privacy notice, Crisp chat with
  consent, the strict Content-Security-Policy and the Apache `.htaccess` are
  all sound and stay.
- The navy/gold palette and the logo are EMFT's identity and stay.

### What is wrong
| Area | Finding |
|---|---|
| Voice | Copy is built from short slogans ("Capability that compounds.", "Measure before you invest.", "Every program. One standard.") that do not join into a story and read as generic AI marketing. Personalisation — EMFT's actual philosophy — is barely stated. |
| Layout | Almost every section is the same pattern: eyebrow + heading + grid of 3–4 bordered "cards" with a number and two lines. Home, About, Assessments, Coaching, Speakers and E-learning all repeat it. |
| Imagery | A handful of CC0 stock photos, used mostly as card thumbnails. No video. No full-width visual storytelling. |
| Type | Source Serif 4 + Libre Franklin at conventional sizes; headings are not expressive. |
| Program catalog | 75 programs, but each row has only a name and a one-line "outcome". 66 of 75 rows link straight to `contact.html`; the visitor never learns what the program contains. |
| Virtual training | Only 2 of the ~10 virtual courses on emergingmarketft.com are represented. Fees, VAT wording, CISI e-learning products and the real registration/payment route were missing. |
| Information architecture | "Solutions", "Programs", "Virtual Courses" and "Learning Portal" overlap; there is no route for an individual learner vs a corporate buyer; professional qualifications (CFA, CISI) have no page at all, although they are a core EMFT offer. |
| CTAs | Nearly every button goes to the same contact form. |

### What the live emergingmarketft.com virtual section actually does (source of truth)
- WordPress (theme `lms-1`), behind Cloudflare.
- Each course has a register link `https://emergingmarketft.com/virtual_training/login/?cid=<id>&catid=<category>`.
  For the FinTech course this forwards (HTTP 301) to a hosted checkout at
  **`emerging-market-financial-training-limited.paymennt.shop`** — i.e. the
  payment provider is **Paymennt** (hosted shop pages; card data never touches
  EMFT's site). The other register links are behind Cloudflare bot protection
  and could not be followed automatically; each must be clicked once by the
  EMFT team to confirm it reaches the right Paymennt product.
- Corporate / group bookings: no self-service flow; the "In-house courses"
  button goes to `/course-inquiry/`. Invoicing is handled by EMFT directly.
- **No cancellation, refund or payment-terms text exists anywhere on the live
  site.** It must be supplied by EMFT; the redesign shows a clearly marked
  placeholder rather than invented terms.

### Virtual courses on the live site
| Course | Fee | Status (21 Dec 2026) | Register link (cid) |
|---|---|---|---|
| Introduction to FinTech Certificate Program (HKU) | USD 1,250 + VAT | Dec 2026 cohort running (9 Dec–20 Jan) | 9718 |
| Strategic Talent Leadership (in person, London) | On request | Registration closed 18 Dec 2026 | register-now-5days |
| CISI UAE Financial Rules & Regulations (e-learning) | USD 375 incl. VAT | Self-paced, no dates | 8399 |
| CISI International Introduction to Securities & Investment (e-learning) | USD 376 incl. VAT | Self-paced | 7931 |
| CISI International Certificate in Wealth & Investment Management (e-learning) | USD 475 incl. VAT | Self-paced | 7930 |
| CISI Kuwait CMA Rules & Regulations | USD 750 + VAT | Dates shown only as "2024" — stale | 8403 |
| AI & ChatGPT | not shown | No dates | 10463 |
| ESG Awareness | not shown | No dates | 10471 |
| Advanced Negotiation Skills | not shown | No dates | 10475 |
| Data Analysis and Visualization (Excel) | not shown | No dates | 10482 |

---

## 2. New information architecture

Header (same simple bar, clearer labels):

- **For organisations** ▾ — Corporate training · Coaching & mentoring · Assessments · Keynote speakers · Case studies
- **Program catalog**
- **Professional qualifications** (CFA, CISI exam preparation) — new page
- **Virtual training** (scheduled live courses + self-paced e-learning, with fees and registration)
- **Digital learning** (custom e-learning, LMS, virtual instructor-led delivery)
- **About**
- العربية · **Contact**

Two journeys are signposted from the homepage and the footer:
*"I'm arranging training for my organisation"* → Corporate training / Contact;
*"I'm developing my own career"* → Virtual training / Qualifications.

`virtual-courses.html` stays as a forwarding page to `virtual-training.html`
so existing links keep working.

---

## 3. Voice — how EMFT writes

The one idea every page carries: **no two organisations are the same, so no
two EMFT programs are the same.** We listen first, design second, and measure
whether it worked.

- Write in full sentences and short paragraphs. A heading may be a phrase, but
  it must say something specific, not a slogan.
- Explain *how* — the diagnostic conversation, the design, the delivery, the
  follow-up — instead of claiming results.
- First person plural ("we"), addressed to a reader ("you", "your team").
- Concrete nouns of the industry: credit committees, supervisory inspections,
  graduate intakes, CISI exams, Basel, IFRS 9 — where true.
- Never invent numbers, clients, testimonials, accreditations, fees or dates.
  If a fact is missing, show `[Content needed: …]` styled as a flag (class
  `content-flag`) so EMFT can fill it in.
- Banned: "unlock", "empower", "elevate", "seamless", "cutting-edge",
  "world-class" (unless quoting a source), "in today's fast-paced world",
  "journey" as a cliché, rhetorical triplets of one-word sentences.

---

## 4. Design system (css/site.css)

- **Type**: *Newsreader* (editorial serif, optical sizes, used large and light
  for display) + *Instrument Sans* (text/UI). Arabic: *Noto Naskh Arabic*
  display + *IBM Plex Sans Arabic* text.
- **Colour**: navy `#0d2744` (brand), ink `#0a1626`, gold `#b8912e` (brand
  accent, used for rules and small labels, never large fills), paper
  `#fbfaf7`, stone `#efebe3`, mist `#c9d5e2`. Dark sections are navy or ink,
  not gradients.
- **Signature**: the *ledger rule* — a fine gold hairline with a small
  section index ("01 — How we work") at the start of major sections, the way
  an annual report marks its chapters.
- **Layouts to vary between** (never the same twice in a row): oversized
  statement; editorial split (text column + image/video); full-bleed media
  band; numbered narrative steps; ledger list (rows with rules, not cards);
  horizontal program rail; pull quote; definition table; accordion (FAQ,
  catalog detail).
- **Motion**: fade/rise reveal on scroll, slow scale on hero media, underline
  sweeps on links. All of it is turned off under `prefers-reduced-motion`.
  Background videos are muted, have a visible pause button and a poster
  image, and do not autoplay on reduced-motion or data-saver.

See `css/site.css` (component comments) for class names.

---

## 5. Bilingual pattern

Each page has `js/i18n-<page>.js` that holds the **Arabic only**; English
lives in the HTML and is read from it at load, so it is never written twice.
Keys are prefixed per page. Shared header/footer strings live in `js/i18n.js`.

---

## 6. Content still needed from EMFT (flagged on the site)
1. Cancellation, refund and payment terms for paid courses.
2. Fees, dates and duration for AI & ChatGPT, ESG Awareness, Advanced
   Negotiation Skills, Data Analysis and Visualization.
3. New dates for CISI Kuwait CMA (currently "2024").
4. Confirmation that every register link reaches the right Paymennt product.
5. Detailed outlines (duration, audience, outcomes) for the 66 catalog
   programs that have only a name and a one-line summary.
6. Real photographs/video of EMFT sessions to replace the licensed stock.
7. Any client names, testimonials or statistics EMFT is permitted to publish.

---

## 7. Update, 22 December 2026: content taken from emergingmarketft.com
- The catalog merges both sources: `scripts/programs-src/programs-base.js` (the
  original 75) and `scripts/programs-src/live.txt` (programs and descriptions
  from the current website). Edit those, then run `bash scripts/build-programs.sh`.
  24 programs are not on the current website; EMFT confirmed they stay (22 Dec 2026).
- Figures are the current website's "At a Glance" numbers. Earlier figures
  (10,000+, 13 cities, 2,400+ days) had no source and are gone.
- Checkout confirmed in a browser for five courses (cid 9718, 8236, 8399, 7931,
  7930): each forwards to its own Paymennt product, priced in AED. Kuwait CMA and
  the four courses without fees have no checkout, so they lead to the enquiry form.
- Still open: see the "[Content needed]" notes on the pages.

## 8. Visual layer (22 December 2026)
Feedback: the first version was too blank. `partials/decorate.pl` now runs at the
end of every page build and adds icons (`assets/icons.svg`, chosen from the English
heading), photo headers, connected step diagrams, exam charts, coloured figures and
catalog picture tiles. Change a page's header photo in `%PHOTO`, an icon in `@RULES`.
Rebuild with `bash partials/rebuild-all.sh` and `bash scripts/build-programs.sh`.
Movement stops for visitors who ask their device for reduced motion.
