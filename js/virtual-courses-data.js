/* EMFT virtual course schedule — the open sessions listed on
   virtual-courses.html. The body below must stay valid JSON: it is parsed by
   scripts/build-virtual-courses.py and read by the browser.

   ============================================================================
   THE THREE SESSIONS BELOW ARE PLACEHOLDERS. They exist so the page can be
   reviewed with content in it. The course names are real, taken from the
   catalog in js/programs-data.js, but the DATES, FEES, SEAT COUNTS and PAYMENT
   LINKS ARE MADE UP.

   Replace or delete every one of them before this site goes on
   www.emergingmarketft.com. Leaving them there advertises courses that are not
   running, and the payment links go nowhere. An empty list is a valid state:
   the page then invites people to ask what is running next, which is the right
   thing to say when nothing is open.
   ============================================================================

   TO ADD A REAL SESSION, copy one of the entries below and fill it in.

   Field by field:
     id      a short unique slug. It becomes the row's anchor, so a session can
             be linked to directly.
     start   first day, as YYYY-MM-DD. The page formats it for each language.
     end     last day. Use the same value as start for a one-day session.
     time    the daily window, written out, including the time zone.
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
     en/ar   tag, name and a one-line summary in each language. Both are
             required: a session with no Arabic text would show English to an
             Arabic reader.

   AFTER EDITING, re-render the page so the schedule works without JavaScript:

       python3 scripts/build-virtual-courses.py
       python3 scripts/build-chrome.py
*/
window.EMFT_VIRTUAL_COURSES =
[
  {
    "id": "financial-statement-analysis-sep-2026",
    "start": "2026-09-30",
    "end": "2026-09-30",
    "time": "09:00–13:00 Gulf Standard Time",
    "seats": "open",
    "fee": {
      "amount": 690,
      "currency": "USD"
    },
    "pay": "https://buy.stripe.com/PLACEHOLDER-replace-before-launch",
    "en": {
      "tag": "Technical",
      "name": "Financial Statement Analysis",
      "summary": "One morning on finding the risk and the value hidden in the statements."
    },
    "ar": {
      "tag": "تقني",
      "name": "تحليل القوائم المالية",
      "summary": "جلسة صباحية واحدة لاكتشاف المخاطر والقيمة المخفية في القوائم المالية."
    }
  },
  {
    "id": "credit-analysis-nov-2026",
    "start": "2026-11-09",
    "end": "2026-11-12",
    "time": "09:00–13:00 Gulf Standard Time",
    "seats": "open",
    "fee": {
      "amount": 1450,
      "currency": "USD"
    },
    "pay": "https://buy.stripe.com/PLACEHOLDER-replace-before-launch",
    "en": {
      "tag": "Technical",
      "name": "Corporate Lending & Credit Analysis",
      "summary": "Four mornings on structuring, assessing and defending corporate credit decisions."
    },
    "ar": {
      "tag": "تقني",
      "name": "الإقراض المؤسسي والتحليل الائتماني",
      "summary": "أربع جلسات صباحية حول هيكلة قرارات الائتمان المؤسسي وتقييمها والدفاع عنها."
    }
  },
  {
    "id": "financial-modelling-dec-2026",
    "start": "2026-12-01",
    "end": "2026-12-03",
    "time": "10:00–13:30 Gulf Standard Time",
    "seats": "filling",
    "fee": {
      "amount": 1150,
      "currency": "USD"
    },
    "pay": "https://buy.stripe.com/PLACEHOLDER-replace-before-launch",
    "en": {
      "tag": "Technical",
      "name": "Financial Modelling in Excel, VBA & Power BI",
      "summary": "Three sessions building models that survive review and drive decisions."
    },
    "ar": {
      "tag": "تقني",
      "name": "النمذجة المالية في Excel وVBA وPower BI",
      "summary": "ثلاث جلسات لبناء نماذج تصمد أمام المراجعة وتقود القرارات."
    }
  },
  {
    "id": "aml-cft-jan-2027",
    "start": "2027-01-19",
    "end": "2027-01-19",
    "time": "09:00–16:00 Gulf Standard Time",
    "seats": "waitlist",
    "fee": null,
    "pay": null,
    "en": {
      "tag": "Regulation",
      "name": "AML/CFT & Financial Crime Compliance",
      "summary": "One full day on meeting regulator expectations and catching what matters."
    },
    "ar": {
      "tag": "رقابة",
      "name": "مكافحة غسل الأموال والامتثال",
      "summary": "يوم كامل حول استيفاء توقعات الجهات الرقابية واكتشاف ما يهم."
    }
  }
]
;
