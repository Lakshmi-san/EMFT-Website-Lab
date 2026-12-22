/* EMFT Program Catalog — search, subject filter, live count and EN/AR names.
   Every program, with its details, is already in the HTML (so the catalog
   works without JavaScript and search engines can read it). This script only
   filters what is there and swaps program names and summaries between English
   and Arabic from js/programs-data.js. Labels are translated by i18n.js. */
(function () {
  'use strict';

  var P = window.EMFT_PROGRAMS || [];
  var rows = Array.prototype.slice.call(document.querySelectorAll('details.prog'));
  if (!rows.length) return;
  var groups = Array.prototype.slice.call(document.querySelectorAll('.cat-group'));
  var input = document.getElementById('pg-search');
  var chips = Array.prototype.slice.call(document.querySelectorAll('#pg-chips .chip'));
  var countEl = document.getElementById('pg-count');
  var none = document.getElementById('pg-none');
  var domain = 'all';

  function lang() { return (window.EMFT_I18N && window.EMFT_I18N.lang) || 'en'; }
  // Case-insensitive, and blind to Arabic diacritics and tatweel, so a search
  // typed without vowel marks still finds a name that has them.
  function norm(s) { return String(s || '').toLowerCase().replace(/[\u064B-\u0652\u0640]/g, ''); }

  rows.forEach(function (r) {
    var p = P[+r.getAttribute('data-i')];
    // Name, summary and what is taught. Audience lists are left out: they repeat
    // across a whole category, so they would match unrelated programs.
    var taught = r.querySelector('.prog-body > div');
    var parts = [r.querySelector('summary').textContent, taught ? taught.textContent : ''];
    if (p) {
      ['en', 'ar'].forEach(function (l) { if (p[l]) parts.push(p[l].name, p[l].outcome, p[l].tag); });
    }
    r._hay = norm(parts.join(' '));
  });

  function apply() {
    var q = norm(input ? input.value.trim() : '');
    var shown = 0;
    rows.forEach(function (r) {
      var ok = (domain === 'all' || r.getAttribute('data-d') === domain) && (!q || r._hay.indexOf(q) !== -1);
      r.hidden = !ok;
      if (ok) shown++;
    });
    groups.forEach(function (g) { g.hidden = !g.querySelector('details.prog:not([hidden])'); });
    if (countEl) {
      countEl.textContent = lang() === 'ar'
        ? 'عدد البرامج المعروضة: ' + shown
        : (shown === 1 ? '1 program' : shown + ' programs');
    }
    if (none) none.hidden = shown > 0;
  }

  function translate() {
    var l = lang();
    rows.forEach(function (r) {
      var p = P[+r.getAttribute('data-i')];
      if (!p) return;
      var t = p[l] || p.en;
      var name = r.querySelector('.prog-name');
      var sum = r.querySelector('.prog-sum');
      if (name) name.textContent = t.name;
      if (sum) sum.textContent = t.outcome;
    });
    if (input) {
      if (!input.hasAttribute('data-ph-en')) input.setAttribute('data-ph-en', input.placeholder);
      input.placeholder = l === 'ar' ? input.getAttribute('data-ph-ar') : input.getAttribute('data-ph-en');
    }
    apply();
  }

  chips.forEach(function (c) {
    c.addEventListener('click', function () {
      domain = c.getAttribute('data-d') || 'all';
      chips.forEach(function (o) { o.setAttribute('aria-pressed', String(o === c)); });
      apply();
    });
  });
  if (input) input.addEventListener('input', apply);
  document.addEventListener('emft:langchange', translate);
  translate();
})();
