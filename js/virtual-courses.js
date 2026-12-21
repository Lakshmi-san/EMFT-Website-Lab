/* EMFT — the course lists on virtual-training.html.
 *
 * Three lists, all built from js/virtual-courses-data.js:
 *   #session-list   scheduled cohorts with dates (hide themselves when past)
 *   #selfpaced-list self-paced e-learning, always open
 *   #tba-list       courses whose dates and/or fees are given on request
 * The same rows are pre-rendered in the HTML so the page works without
 * JavaScript; this file rebuilds them in the reader's language and again on
 * every language switch. Rows are built with createElement/textContent only.
 */
(function () {
  'use strict';

  var lists = {
    scheduled: document.getElementById('session-list'),
    selfpaced: document.getElementById('selfpaced-list'),
    tba: document.getElementById('tba-list')
  };
  var empty = document.getElementById('no-sessions');
  if (!lists.scheduled && !lists.selfpaced && !lists.tba) return;

  var COURSES = window.EMFT_VIRTUAL_COURSES || [];
  var ENQUIRY = 'contact.html?interest=' + encodeURIComponent('Virtual Courses');

  /* Labels. Arabic comes from js/i18n-virtual-training.js; English falls back
     to this table, so a label still reads correctly on a page that has no
     pre-rendered copy of it. */
  var EN = {
    vt_l_dates: 'Dates', vt_l_sched: 'Schedule', vt_l_format: 'Format', vt_l_fee: 'Fee',
    vt_l_onreq: 'Fee on request', vt_l_plusvat: 'per participant, plus VAT',
    vt_l_inclvat: 'per participant, VAT included', vt_l_per: 'per participant',
    vt_l_pay: 'Register and pay', vt_l_reg: 'Register', vt_l_ask: 'Ask about dates',
    vt_l_more: 'Course details', vt_l_tbadates: 'Dates to be announced',
    vt_s_open: 'Places open', vt_s_filling: 'Filling up', vt_s_waitlist: 'Waitlist only',
    vt_s_full: 'Fully booked', vt_s_selfpaced: 'Start any time', vt_s_tba: 'On request',
    vt_l_newtab: '(opens in a new tab)'
  };
  var SEAT = { open: 'vt_s_open', filling: 'vt_s_filling', waitlist: 'vt_s_waitlist', full: 'vt_s_full', selfpaced: 'vt_s_selfpaced', tba: 'vt_s_tba' };

  function lang() { return (window.EMFT_I18N && window.EMFT_I18N.lang) || 'en'; }
  function t(key) {
    var v = window.EMFT_I18N && window.EMFT_I18N.lookup && window.EMFT_I18N.lookup(key);
    if (lang() === 'ar' && v) return v;
    return EN[key] || v || '';
  }
  function locale() { return lang() === 'ar' ? 'ar-u-ca-gregory-nu-latn' : 'en-GB'; }

  function parseDay(value) {
    var p = String(value || '').split('-');
    if (p.length !== 3) return null;
    var d = new Date(Date.UTC(+p[0], +p[1] - 1, +p[2]));
    return isNaN(d.getTime()) ? null : d;
  }
  function part(date, opts) {
    try { opts.timeZone = 'UTC'; return new Intl.DateTimeFormat(locale(), opts).format(date); }
    catch (e) { return date.toISOString().slice(0, 10); }
  }
  function range(a, b) {
    var s = parseDay(a), e = parseDay(b) || s;
    if (!s) return '';
    var full = { day: 'numeric', month: 'long', year: 'numeric' };
    if (s.getTime() === e.getTime()) return part(s, full);
    if (s.getUTCFullYear() !== e.getUTCFullYear()) return part(s, full) + ' – ' + part(e, full);
    if (s.getUTCMonth() !== e.getUTCMonth()) return part(s, { day: 'numeric', month: 'long' }) + ' – ' + part(e, full);
    return part(s, { day: 'numeric' }) + '–' + part(e, full);
  }

  var SYMBOL = { USD: '$', GBP: '\u00a3', EUR: '\u20ac', AED: 'AED ', SAR: 'SAR ' };
  function money(fee) {
    if (!fee || typeof fee.amount !== 'number') return null;
    var c = fee.currency || 'USD', amt;
    try { amt = new Intl.NumberFormat(lang() === 'ar' ? 'ar-u-nu-latn' : 'en-GB', { maximumFractionDigits: 0 }).format(fee.amount); }
    catch (e) { amt = String(Math.round(fee.amount)); }
    return (SYMBOL[c] || c + ' ') + amt;
  }

  /* Today in Dubai, YYYY-MM-DD (no daylight saving: UTC+4 fallback). */
  function today() {
    try {
      var parts = new Intl.DateTimeFormat('en-GB', { timeZone: 'Asia/Dubai', year: 'numeric', month: '2-digit', day: '2-digit' }).formatToParts(new Date());
      var g = function (k) { for (var i = 0; i < parts.length; i++) if (parts[i].type === k) return parts[i].value; return ''; };
      return g('year') + '-' + g('month') + '-' + g('day');
    } catch (e) { return new Date(Date.now() + 4 * 3600 * 1000).toISOString().slice(0, 10); }
  }

  function group(c) {
    if (c.selfpaced) return 'selfpaced';
    if (!c.start) return 'tba';
    return 'scheduled';
  }
  /* A scheduled course is listed until the day before it starts, or through
     its `closes` date when it has one. Self-paced and on-request courses are
     always listed. */
  function listed(c, now) {
    if (!c || !(c.en || c.ar)) return false;
    if (group(c) !== 'scheduled') return true;
    return c.closes ? String(c.closes) >= now : String(c.start) > now;
  }

  function el(tag, cls, text) {
    var n = document.createElement(tag);
    if (cls) n.className = cls;
    if (text) n.textContent = text;
    return n;
  }
  function fact(label, value, extra) {
    var w = el('div', 'session-fact');
    w.appendChild(el('dt', null, label));
    var dd = el('dd');
    var s = el('span', null, value);
    s.setAttribute('dir', 'auto');
    dd.appendChild(s);
    if (extra) dd.appendChild(el('span', 'session-per', extra));
    w.appendChild(dd);
    return w;
  }

  function row(c) {
    var copy = c[lang()] || c.en || {};
    var g = group(c);
    var seats = g === 'scheduled' ? (SEAT[c.seats] ? c.seats : 'open') : g;
    var closed = seats === 'full' || seats === 'waitlist';

    var art = el('article', 'session');
    if (c.id) art.id = String(c.id);

    var main = el('div', 'session-main');
    if (copy.tag) main.appendChild(el('span', 'session-tag', copy.tag));
    var h = el('h3', 'session-name', copy.name || '');
    main.appendChild(h);
    if (copy.summary) main.appendChild(el('p', 'session-summary', copy.summary));
    art.appendChild(main);

    var facts = el('dl', 'session-facts');
    if (g === 'scheduled') facts.appendChild(fact(t('vt_l_dates'), range(c.start, c.end)));
    else if (g === 'tba') facts.appendChild(fact(t('vt_l_dates'), t('vt_l_tbadates')));
    if (copy.time) facts.appendChild(fact(g === 'scheduled' ? t('vt_l_sched') : t('vt_l_format'), copy.time));
    var price = money(c.fee);
    if (price) {
      var note = c.vat === 'incl' ? t('vt_l_inclvat') : c.vat === 'plus' ? t('vt_l_plusvat') : t('vt_l_per');
      facts.appendChild(fact(t('vt_l_fee'), price, note));
    } else {
      facts.appendChild(fact(t('vt_l_fee'), t('vt_l_onreq')));
    }
    art.appendChild(facts);

    var act = el('div', 'session-act');
    act.appendChild(el('span', 'session-seats seats-' + (g === 'scheduled' ? seats : g === 'selfpaced' ? 'open' : 'filling'), t(SEAT[seats])));
    var cta;
    if (c.pay && !closed) {
      // "Register and pay" only where there is a price and a place to take
      // now; an undated course registers interest and confirms the fee first.
      cta = el('a', 'btn-solid', price && g !== 'tba' ? t('vt_l_pay') : t('vt_l_reg'));
      cta.href = String(c.pay);
      cta.target = '_blank';
      cta.rel = 'noopener';
      cta.appendChild(el('span', 'visually-hidden', ' ' + t('vt_l_newtab')));
    } else {
      cta = el('a', 'btn-solid', t('vt_l_ask'));
      cta.href = ENQUIRY;
    }
    act.appendChild(cta);
    if (c.details) {
      var more = el('a', 'btn-outline', t('vt_l_more'));
      more.href = String(c.details);
      act.appendChild(more);
    }
    art.appendChild(act);
    return art;
  }

  function render() {
    var now = today();
    var buckets = { scheduled: [], selfpaced: [], tba: [] };
    COURSES.forEach(function (c) { if (listed(c, now)) buckets[group(c)].push(c); });
    buckets.scheduled.sort(function (a, b) { return String(a.start).localeCompare(String(b.start)); });

    Object.keys(lists).forEach(function (k) {
      var node = lists[k];
      if (!node) return;
      node.textContent = '';
      buckets[k].forEach(function (c) { node.appendChild(row(c)); });
    });
    if (lists.scheduled) {
      var none = buckets.scheduled.length === 0;
      lists.scheduled.hidden = none;
      if (empty) empty.hidden = !none;
    }
  }

  try {
    render();
    document.addEventListener('emft:langchange', function () { try { render(); } catch (e) { /* keep page */ } });
  } catch (e) { /* leave the pre-rendered rows */ }
})();
