#!/usr/bin/env python3
"""Pre-render the three course lists in virtual-training.html from
js/virtual-courses-data.js, so the page reads correctly without JavaScript.

    python3 scripts/build-virtual-courses.py

Mirrors js/virtual-courses.js exactly:
  - scheduled cohorts (have `start`) go between SESSIONS:START/END and are
    listed until the day before they start, or through `closes`;
  - self-paced e-learning (`selfpaced: true`) goes between SELFPACED:START/END;
  - courses with no dates go between TBA:START/END;
  - fee text follows `vat` ("incl" / "plus" / none); no fee = "Fee on request";
  - "Register and pay" only for priced, non-TBA courses, else "Register";
  - `details` adds a "Course details" button.
Rows are written in English; the browser rebuilds them in the reader's
language. Not run in the lab (no Python on the build machine) — the lists in
virtual-training.html were captured from the browser render instead.
"""
import datetime
import html
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, 'js', 'virtual-courses-data.js')
PAGE = os.path.join(ROOT, 'virtual-training.html')

L = {
    'dates': 'Dates', 'sched': 'Schedule', 'format': 'Format', 'fee': 'Fee',
    'onreq': 'Fee on request', 'plusvat': 'per participant, plus VAT',
    'inclvat': 'per participant, VAT included', 'per': 'per participant',
    'pay': 'Register and pay', 'reg': 'Register', 'ask': 'Ask about dates',
    'more': 'Course details', 'tbadates': 'Dates to be announced',
    'newtab': ' (opens in a new tab)',
}
SEATS = {'open': 'Places open', 'filling': 'Filling up', 'waitlist': 'Waitlist only',
         'full': 'Fully booked', 'selfpaced': 'Start any time', 'tba': 'On request'}
ENQUIRY = 'contact.html?interest=Virtual%20Courses'
SYMBOL = {'USD': '$', 'GBP': '£', 'EUR': '€', 'AED': 'AED ', 'SAR': 'SAR '}
e = html.escape


def read_rows():
    text = open(DATA, encoding='utf-8').read()
    m = re.search(r'window\.EMFT_VIRTUAL_COURSES\s*=\s*(\[.*?\])\s*;', text, re.S)
    if not m:
        raise SystemExit('could not find the course list in %s' % DATA)
    return json.loads(m.group(1))


def day(v):
    try:
        return datetime.date.fromisoformat(str(v))
    except (TypeError, ValueError):
        return None


def date_range(a, b):
    s = day(a)
    t = day(b) or s
    if not s:
        return ''
    full = lambda d: '%d %s %d' % (d.day, d.strftime('%B'), d.year)
    if s == t:
        return full(s)
    if s.year != t.year:
        return '%s – %s' % (full(s), full(t))
    if s.month != t.month:
        return '%d %s – %s' % (s.day, s.strftime('%B'), full(t))
    return '%d–%s' % (s.day, full(t))


def money(fee):
    if not isinstance(fee, dict) or not isinstance(fee.get('amount'), (int, float)):
        return None
    c = fee.get('currency') or 'USD'
    return '%s%s' % (SYMBOL.get(c, c + ' '), format(int(fee['amount']), ','))


def group(c):
    if c.get('selfpaced'):
        return 'selfpaced'
    if not c.get('start'):
        return 'tba'
    return 'scheduled'


def today_in_dubai():
    return (datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(hours=4)).date().isoformat()


def listed(c, now):
    if not (c.get('en') or c.get('ar')):
        return False
    if group(c) != 'scheduled':
        return True
    if c.get('closes'):
        return str(c['closes']) >= now
    return str(c['start']) > now


def fact(label, value, extra=None):
    per = '<span class="session-per">%s</span>' % e(extra) if extra else ''
    return ('<div class="session-fact"><dt>%s</dt><dd><span dir="auto">%s</span>%s</dd></div>'
            % (e(label), e(value), per))


def row(c):
    copy = c.get('en') or {}
    g = group(c)
    seats = (c.get('seats') if c.get('seats') in SEATS else 'open') if g == 'scheduled' else g
    closed = seats in ('full', 'waitlist')
    out = ['<article class="session"%s>' % (' id="%s"' % e(str(c['id'])) if c.get('id') else '')]
    out.append('<div class="session-main">')
    if copy.get('tag'):
        out.append('<span class="session-tag">%s</span>' % e(copy['tag']))
    out.append('<h3 class="session-name">%s</h3>' % e(copy.get('name', '')))
    if copy.get('summary'):
        out.append('<p class="session-summary">%s</p>' % e(copy['summary']))
    out.append('</div><dl class="session-facts">')
    if g == 'scheduled':
        out.append(fact(L['dates'], date_range(c.get('start'), c.get('end'))))
    elif g == 'tba':
        out.append(fact(L['dates'], L['tbadates']))
    if copy.get('time'):
        out.append(fact(L['sched'] if g == 'scheduled' else L['format'], copy['time']))
    price = money(c.get('fee'))
    if price:
        note = {'incl': L['inclvat'], 'plus': L['plusvat']}.get(c.get('vat'), L['per'])
        out.append(fact(L['fee'], price, note))
    else:
        out.append(fact(L['fee'], L['onreq']))
    badge = seats if g == 'scheduled' else ('open' if g == 'selfpaced' else 'filling')
    out.append('</dl><div class="session-act"><span class="session-seats seats-%s">%s</span>'
               % (badge, e(SEATS[seats])))
    if c.get('pay') and not closed:
        label = L['pay'] if price and g != 'tba' else L['reg']
        out.append('<a class="btn-solid" href="%s" target="_blank" rel="noopener">%s'
                   '<span class="visually-hidden">%s</span></a>'
                   % (e(str(c['pay']), quote=True), e(label), e(L['newtab'])))
    else:
        out.append('<a class="btn-solid" href="%s">%s</a>' % (ENQUIRY, e(L['ask'])))
    if c.get('details'):
        out.append('<a class="btn-outline" href="%s">%s</a>' % (e(str(c['details']), quote=True), e(L['more'])))
    out.append('</div></article>')
    return '          ' + ''.join(out) + '\n'


def replace_list(page, start, end, div_open, rows):
    pat = re.compile(re.escape(start) + r'.*?' + re.escape(end), re.S)
    body = start + '\n' + div_open + '\n' + ''.join(rows) + '        </div>\n'
    return pat.sub(lambda _: body + (EXTRA.get(start, '')) + end, page)


EXTRA = {}


def main():
    courses = read_rows()
    now = today_in_dubai()
    buckets = {'scheduled': [], 'selfpaced': [], 'tba': []}
    for c in courses:
        if listed(c, now):
            buckets[group(c)].append(c)
    buckets['scheduled'].sort(key=lambda c: str(c.get('start')))

    page = open(PAGE, encoding='utf-8').read()
    none = not buckets['scheduled']
    EXTRA['<!-- SESSIONS:START -->'] = (
        '        <div class="no-sessions" id="no-sessions"%s>\n'
        '          <h3 data-i18n="vt_31">No cohorts are open for registration right now.</h3>\n'
        '          <p data-i18n="vt_32">New dates appear here as soon as they are confirmed. Tell us which course you are interested in and we will let you know when it next runs.</p>\n'
        '          <a class="btn-solid" href="%s" data-i18n="vt_33">Ask about dates</a>\n'
        '        </div>\n' % ('' if none else ' hidden', ENQUIRY))
    page = replace_list(page, '<!-- SESSIONS:START -->', '<!-- SESSIONS:END -->',
                        '        <div class="session-list" id="session-list" aria-label="Scheduled cohorts" data-i18n-aria="vt_28"%s>' % (' hidden' if none else ''),
                        [row(c) for c in buckets['scheduled']])
    page = replace_list(page, '<!-- SELFPACED:START -->', '<!-- SELFPACED:END -->',
                        '        <div class="session-list" id="selfpaced-list" aria-label="Self-paced e-learning" data-i18n-aria="vt_34">',
                        [row(c) for c in buckets['selfpaced']])
    page = replace_list(page, '<!-- TBA:START -->', '<!-- TBA:END -->',
                        '        <div class="session-list" id="tba-list" aria-label="Courses on request" data-i18n-aria="vt_37">',
                        [row(c) for c in buckets['tba']])
    open(PAGE, 'w', encoding='utf-8').write(page)
    print('virtual-training.html: %d scheduled, %d self-paced, %d on request'
          % (len(buckets['scheduled']), len(buckets['selfpaced']), len(buckets['tba'])))


if __name__ == '__main__':
    sys.exit(main())
