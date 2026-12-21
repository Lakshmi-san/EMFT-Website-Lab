#!/usr/bin/env python3
# NOTE (redesign, Dec 2026): this script targets the OLD page markup. Do not run it on the
# redesigned site; pages are now assembled with partials/build-page.sh (see REDESIGN.md).
"""Write the shared header, footer and consent banner into every page.

The site has no build step and no templating, so the chrome is kept identical
by generating it here and splicing it into each file between marker comments.
Run this after changing the navigation, the footer, or the contact details:

    python3 scripts/build-chrome.py

On the first run the markers do not exist yet, so the script matches the
existing <header>/<footer> elements instead and leaves the markers behind for
next time.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

EMAIL = "info@emergingmarketft.com"
# Main switchboard. The legacy site carries two numbers — this Dubai landline
# and a +971 50 400 1195 mobile — so it is defined once, here, and nowhere else.
TEL_DISPLAY = "+971 4 250 9783"
TEL_HREF = "+97142509783"
LINKEDIN = "https://www.linkedin.com/company/emergingmarketft"

# key: (filename, nav item to mark current)
PAGES = [
    ("index.html", None),
    ("programs.html", "programs"),
    ("case-studies.html", "cases"),
    ("about.html", "about"),
    ("contact.html", "contact"),
    ("elearning.html", "elearning"),
    ("virtual-courses.html", "virtual-courses"),
    ("coaching.html", "coaching"),
    ("assessments.html", "assessments"),
    ("speakers.html", "speakers"),
    ("privacy.html", None),
    ("terms.html", None),
]

# The generated flagship detail pages all live under the Programs nav item.
PAGES += [
    (path.name, "programs")
    for path in sorted(ROOT.glob("program-*.html"))
]

# Scheduled-course detail pages (the Know more links on virtual-courses.html)
# sit under the Virtual Courses nav item.
PAGES += [
    (path.name, "virtual-courses")
    for path in sorted(ROOT.glob("course-*.html"))
]

SOLUTIONS = [
    ("coaching.html", "Coaching &amp; Technical Mentoring", "navCoaching"),
    ("assessments.html", "Assessments", "navAssessments"),
    ("speakers.html", "Keynote Speakers", "navSpeakers"),
    ("elearning.html", "Digital Learning", "navDigital"),
    ("index.html#services", "All Services", "navServices"),
]


def header(current):
    def cur(key):
        return ' aria-current="page"' if current == key else ""

    # A Solutions page marks its own sub-link; CSS lifts the marker onto the
    # group label with :has(), so the open section shows before the menu does.
    items = "\n".join(
        '              <li><a href="%s"%s data-i18n="%s">%s</a></li>'
        % (href, cur(href.split(".")[0]), key, label)
        for href, label, key in SOLUTIONS
    )
    return """  <header class="site-header">
    <div class="header-inner">
      <a class="logo" href="index.html" aria-label="EMFT — Emerging Market Financial Training, home" data-i18n-aria="logoHome">
        <img src="assets/img/emft-logo.png" alt="Emerging Market Financial Training" width="230" height="68">
      </a>
      <button class="nav-toggle" aria-expanded="false" aria-controls="primary-nav">
        <span class="visually-hidden">Menu</span>
        <span class="nav-toggle-bar" aria-hidden="true"></span>
        <span class="nav-toggle-bar" aria-hidden="true"></span>
        <span class="nav-toggle-bar" aria-hidden="true"></span>
      </button>
      <nav id="primary-nav" class="primary-nav" aria-label="Primary" data-i18n-aria="navPrimary">
        <ul>
          <li class="nav-group">
            <span class="nav-group-label" aria-hidden="true" data-i18n="navSolutions">Solutions</span>
            <button type="button" class="nav-group-toggle" aria-expanded="false" aria-controls="solutions-menu"%s>
              <span data-i18n="navSolutions">Solutions</span>
            </button>
            <ul id="solutions-menu" class="nav-group-menu">
%s
            </ul>
          </li>
          <li><a href="programs.html"%s data-i18n="navPrograms">Programs</a></li>
          <li><a href="case-studies.html"%s data-i18n="navCases">Case Studies</a></li>
          <li><a href="about.html"%s data-i18n="navAbout">About</a></li>
          <li><a href="virtual-courses.html"%s data-i18n="navVirtual">Virtual Courses</a></li>
          <li><a href="https://emergingmarketft.com/elearning/" target="_blank" rel="noopener" class="nav-external"%s data-i18n="navPortal">Learning Portal</a></li>
          <li><button type="button" class="lang-toggle" id="lang-toggle">العربية</button></li>
          <li><a class="nav-contact" href="contact.html"%s data-i18n="navContact">Contact</a></li>
        </ul>
      </nav>
    </div>
  </header>""" % (
        "",
        items,
        cur("programs"),
        cur("cases"),
        cur("about"),
        cur("virtual-courses"),
        cur("portal"),
        cur("contact"),
    )


FOOTER = """  <footer class="site-footer">
    <div class="container">
      <div class="footer-grid">
        <div class="footer-brand">
          <div class="footer-brand-name">Emerging Market Financial Training</div>
          <p data-i18n="footBlurb">Practitioner-led training, assessment and coaching for financial institutions, government entities and corporates.</p>
        </div>
        <nav class="footer-col" aria-label="Footer — solutions" data-i18n-aria="footNavSolutions">
          <h2 class="footer-heading" data-i18n="navSolutions">Solutions</h2>
          <a href="index.html#services" data-i18n="navServices">Services</a>
          <a href="programs.html" data-i18n="navPrograms">Programs</a>
          <a href="virtual-courses.html" data-i18n="navVirtual">Virtual Courses</a>
          <a href="coaching.html" data-i18n="navCoaching">Coaching &amp; Mentoring</a>
          <a href="assessments.html" data-i18n="navAssessments">Assessments</a>
          <a href="speakers.html" data-i18n="navSpeakers">Keynote Speakers</a>
        </nav>
        <nav class="footer-col" aria-label="Footer — company" data-i18n-aria="footNavCompany">
          <h2 class="footer-heading" data-i18n="footCompany">Company</h2>
          <a href="about.html" data-i18n="navAbout">About</a>
          <a href="case-studies.html" data-i18n="navCases">Case Studies</a>
          <a href="contact.html" data-i18n="navContact">Contact</a>
          <a href="https://emergingmarketft.com/elearning/" target="_blank" rel="noopener" class="nav-external" data-i18n="navPortal">Learning Portal</a>
        </nav>
        <nav class="footer-col" aria-label="Footer — contact" data-i18n-aria="footNavContact">
          <h2 class="footer-heading" data-i18n="navContact">Contact</h2>
          <!-- dir="ltr": a Latin address or a phone number reverses visually
               inside an RTL paragraph without it. -->
          <a href="mailto:{email}" dir="ltr">{email}</a>
          <a href="tel:{tel_href}" dir="ltr">{tel}</a>
          <a href="{linkedin}" target="_blank" rel="noopener">LinkedIn</a>
        </nav>
        <div class="footer-col">
          <h2 class="footer-heading" data-i18n="footOffices">Offices</h2>
          <span data-i18n="footLondon">London, United Kingdom</span>
          <span data-i18n="footDubai">Dubai, United Arab Emirates</span>
          <span data-i18n="footAbuDhabi">Abu Dhabi, United Arab Emirates</span>
          <span data-i18n="footRiyadh">Riyadh, Saudi Arabia</span>
          <span><span data-i18n="footSingapore">Singapore</span> <span class="soon-tag" data-i18n="footSoon">Opening soon</span></span>
        </div>
      </div>
      <div class="footer-legal">
        <span>EMFT &copy; <span id="year">2026</span>. <span data-i18n="footRights">All rights reserved.</span></span>
        <span class="footer-legal-links">
          <a href="privacy.html" data-i18n="footPrivacy">Privacy Policy</a>
          <a href="terms.html" data-i18n="footTerms">Terms of Use</a>
        </span>
      </div>
    </div>
  </footer>

  <div class="cookie-banner" id="cookie-banner" role="region" aria-label="Privacy notice" data-i18n-aria="cookieRegion" hidden>
    <div class="cookie-inner">
      <!-- No data-i18n here: the string wraps a link, and the translator swaps
           textContent, which would drop the anchor. -->
      <p><span data-i18n="cookieText">This site stores your language choice and this notice's dismissal in your browser. Nothing is shared with advertisers.</span> <a href="privacy.html" data-i18n="footPrivacy">Privacy Policy</a></p>
      <div class="cookie-actions">
        <button type="button" id="cookie-accept" data-i18n="cookieOk">Got it</button>
        <a class="ghost" href="privacy.html" role="button" data-i18n="cookieMore">Read more</a>
      </div>
    </div>
  </div>

  <!-- Live chat. Only the launcher and this notice ship with the page; the
       chat itself (Crisp) loads after the visitor presses Start chat. The
       launcher stays hidden until js/chat.js has a website ID to use. -->
  <button type="button" class="chat-launch" id="chat-launch" aria-controls="chat-consent" aria-expanded="false" hidden>
    <svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M21 12a8 8 0 0 1-8 8H8l-5 3 1.2-4A8 8 0 1 1 21 12z"/></svg>
    <span data-i18n="chatLaunch">Chat with us</span>
  </button>
  <div class="chat-consent" id="chat-consent" role="dialog" aria-labelledby="chat-consent-title" hidden>
    <h2 id="chat-consent-title" data-i18n="chatTitle">Start a live chat?</h2>
    <p><span data-i18n="chatBody">Chat is provided by Crisp. Starting it loads Crisp's software and stores a small cookie so the conversation can continue if you move between pages. Nothing loads until you choose to.</span> <a href="privacy.html" data-i18n="footPrivacy">Privacy Policy</a></p>
    <div class="chat-consent-actions">
      <button type="button" id="chat-start" data-i18n="chatStart">Start chat</button>
      <button type="button" class="ghost" id="chat-later" data-i18n="chatLater">Not now</button>
    </div>
  </div>""".format(email=EMAIL, tel=TEL_DISPLAY, tel_href=TEL_HREF, linkedin=LINKEDIN)


HDR_START, HDR_END = "<!-- CHROME:HEADER -->", "<!-- /CHROME:HEADER -->"
FTR_START, FTR_END = "<!-- CHROME:FOOTER -->", "<!-- /CHROME:FOOTER -->"


def splice(text, start, end, new, fallback):
    """Replace between markers, or match `fallback` the first time round."""
    block = "%s\n%s\n%s" % (start, new, end)
    if start in text and end in text:
        return re.sub(
            re.escape(start) + r".*?" + re.escape(end), lambda _: block, text, flags=re.S
        )
    if not fallback.search(text):
        raise SystemExit("no marker and no match in page")
    return fallback.sub(lambda _: block, text, count=1)


HDR_RE = re.compile(r'  <header class="site-header">.*?</header>', re.S)
FTR_RE = re.compile(r'  <footer class="(?:site-footer|footer-slim)".*?</footer>', re.S)


def main():
    for name, current in PAGES:
        path = ROOT / name
        if not path.exists():
            print("skip (missing) %s" % name)
            continue
        text = path.read_text(encoding="utf-8")
        text = splice(text, HDR_START, HDR_END, header(current), HDR_RE)
        text = splice(text, FTR_START, FTR_END, FOOTER, FTR_RE)
        path.write_text(text, encoding="utf-8")
        print("chrome  %s" % name)


if __name__ == "__main__":
    sys.exit(main())
