/* EMFT virtual course schedule — the open sessions listed on
   virtual-courses.html. The body below must stay valid JSON: it is parsed by
   scripts/build-virtual-courses.py and read by the browser.

   TO ADD A REAL SESSION, copy one of the entries below and fill it in.
   An empty list is a valid state: the page then invites people to ask what
   is running next.

   `pay` can be any registration page that takes payment, not only a Stripe
   Payment Link: the FinTech program uses EMFT's own virtual_training
   registration, which handles details and payment.

   Field by field:
     id      a short unique slug. It becomes the row's anchor, so a session can
             be linked to directly.
     start   first day, as YYYY-MM-DD. The page formats it for each language.
     end     last day. Use the same value as start for a one-day session.
     time    the daily window, written out, including the time zone. Put it
             inside en and ar (see below) so each language gets its own; a
             top-level `time` is only a fallback and shows as-is in both.
     seats   "open", "filling", "waitlist" or "full". Anything else reads as
             open. "full" and "waitlist" replace the payment button with the
             enquiry form, whatever `pay` says.
     fee     {"amount": <number>, "currency": "USD"} — or null, which shows
             "Fee on request" instead of a price.
     pay     a Stripe Payment Link for this session, or null. With a link the
             row offers Register and pay; without one it offers Request a
             place, which opens the contact form. Create the link in the
             Stripe dashboard under Payment links, one per session, and set
             its quantity limit to the seats you are willing to sell.
     en/ar   tag, name, a one-line summary and the daily time in each
             language. Both are required: a session with no Arabic text would
             show English to an Arabic reader. Write the times as
               en: "09:00–13:00 Gulf Standard Time"
               ar: "من 09:00 إلى 13:00 بتوقيت الخليج"
             The Arabic uses words rather than a dash, because a dash between
             two times flips the range when it sits in right-to-left text.

   Sessions drop off the page by themselves from the day they start (Dubai
   time), so past dates never need deleting just to hide them.

   AFTER EDITING, re-render the page so the schedule works without JavaScript:

       python3 scripts/build-virtual-courses.py
       python3 scripts/build-chrome.py
*/
window.EMFT_VIRTUAL_COURSES =
[
  {
    "id": "intro-fintech-dec-2026",
    "start": "2026-12-09",
    "end": "2027-01-20",
    "seats": "open",
    "fee": {
      "amount": 1250,
      "currency": "USD"
    },
    "pay": "https://emergingmarketft.com/virtual_training/login/?cid=9718&catid=fintech-saudi",
    "en": {
      "tag": "FinTech",
      "name": "Introduction to FinTech Certificate Program",
      "summary": "Seven weeks with Hong Kong University: e-learning plus a weekly live Zoom session, ending with a pitch of your own FinTech solution. In English; fee excludes VAT.",
      "time": "One evening a week, 18:00–21:00 KSA time (Tuesday or Wednesday cohort)"
    },
    "ar": {
      "tag": "التقنية المالية",
      "name": "برنامج شهادة مقدمة في التقنية المالية",
      "summary": "سبعة أسابيع مع جامعة هونغ كونغ: تعلّم إلكتروني وجلسة مباشرة أسبوعية عبر Zoom، تُختتم بعرض حل تقني مالي من تصميمك. يُقدَّم باللغة الإنجليزية، والرسوم لا تشمل ضريبة القيمة المضافة.",
      "time": "مساء يوم واحد أسبوعياً، من 18:00 إلى 21:00 بتوقيت السعودية (مجموعة الثلاثاء أو الأربعاء)"
    }
  }
]
;
