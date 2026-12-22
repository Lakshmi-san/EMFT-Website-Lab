/* EMFT — interface behaviour for the redesigned pages.
   Mobile menu, header dropdowns, header shadow on scroll, reveal-on-scroll,
   background-video control and the footer year. No dependencies. Everything
   degrades to a working, fully visible page without JavaScript. */
(function () {
  'use strict';

  var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var saveData = navigator.connection && navigator.connection.saveData;

  /* Mobile menu ------------------------------------------------------------ */
  var toggle = document.querySelector('.nav-toggle');
  var nav = document.getElementById('primary-nav');
  function setNav(open) {
    document.body.classList.toggle('nav-open', open);
    if (toggle) toggle.setAttribute('aria-expanded', String(open));
  }
  if (toggle && nav) {
    toggle.addEventListener('click', function () { setNav(!document.body.classList.contains('nav-open')); });
    nav.addEventListener('click', function (e) { if (e.target.closest('a')) setNav(false); });
  }

  /* Dropdowns -------------------------------------------------------------- */
  var menus = Array.prototype.slice.call(document.querySelectorAll('.has-menu'));
  function closeMenus(except) {
    menus.forEach(function (m) {
      if (m === except) return;
      m.classList.remove('is-open');
      var b = m.querySelector('.menu-toggle');
      if (b) b.setAttribute('aria-expanded', 'false');
    });
  }
  menus.forEach(function (m) {
    var b = m.querySelector('.menu-toggle');
    if (!b) return;
    b.addEventListener('click', function (e) {
      e.stopPropagation();
      var open = !m.classList.contains('is-open');
      closeMenus(m);
      m.classList.toggle('is-open', open);
      b.setAttribute('aria-expanded', String(open));
    });
  });
  document.addEventListener('click', function (e) { if (!e.target.closest('.has-menu')) closeMenus(); });
  document.addEventListener('keydown', function (e) {
    if (e.key !== 'Escape') return;
    closeMenus();
    if (document.body.classList.contains('nav-open')) { setNav(false); if (toggle) toggle.focus(); }
  });

  /* Header rule once the page scrolls ------------------------------------- */
  var header = document.querySelector('.site-header');
  if (header) {
    var onScroll = function () { header.classList.toggle('is-scrolled', window.scrollY > 8); };
    onScroll();
    window.addEventListener('scroll', onScroll, { passive: true });
  }

  /* Reveal on scroll ------------------------------------------------------- */
  var reveal = document.querySelectorAll('[data-reveal]');
  if ('IntersectionObserver' in window && !reduce) {
    var fired = false;
    var io = new IntersectionObserver(function (entries) {
      fired = true;
      entries.forEach(function (en) {
        if (en.isIntersecting) { en.target.classList.add('is-in'); io.unobserve(en.target); }
      });
    }, { rootMargin: '0px 0px -8% 0px', threshold: 0.08 });
    reveal.forEach(function (el) { io.observe(el); });
    // Safety net: if the observer never reports (throttled background tab,
    // unusual embed), show everything rather than leave blocks invisible.
    setTimeout(function () {
      if (!fired) reveal.forEach(function (el) { el.classList.add('is-in'); });
    }, 2500);
  } else {
    reveal.forEach(function (el) { el.classList.add('is-in'); });
  }

  /* Background video: autoplay only when motion is welcome; pause button. -- */
  document.querySelectorAll('video[data-bg]').forEach(function (v) {
    var btn = v.closest('.hero, .band, .frame') && v.closest('.hero, .band, .frame').querySelector('.media-pause');
    v.muted = true;
    if (reduce || saveData) {
      v.removeAttribute('autoplay');
      v.pause();
      if (btn) btn.setAttribute('aria-pressed', 'true');
    } else {
      var p = v.play();
      if (p && p.catch) p.catch(function (e) { // AbortError = paused by us while off-screen, not blocked
        if (btn && e && e.name === 'NotAllowedError') btn.setAttribute('aria-pressed', 'true');
      });
    }
    if (btn) {
      btn.addEventListener('click', function () {
        if (v.paused) { v.play(); btn.setAttribute('aria-pressed', 'false'); }
        else { v.pause(); btn.setAttribute('aria-pressed', 'true'); }
      });
    }
    // Stop decoding off-screen video.
    if ('IntersectionObserver' in window) {
      new IntersectionObserver(function (en) {
        en.forEach(function (x) {
          if (btn && btn.getAttribute('aria-pressed') === 'true') return;
          if (x.isIntersecting) { var q = v.play(); if (q && q.catch) q.catch(function () {}); } else { v.pause(); }
        });
      }).observe(v);
    }
  });

  /* Gentle parallax on full-bleed bands ------------------------------------ */
  var bands = document.querySelectorAll('.band-media > img, .band-media > video');
  if (bands.length && !reduce) {
    var ticking = false;
    var move = function () {
      bands.forEach(function (m) {
        var r = m.parentNode.getBoundingClientRect();
        if (r.bottom < 0 || r.top > window.innerHeight) return;
        var p = (r.top + r.height / 2 - window.innerHeight / 2) / window.innerHeight;
        m.style.transform = 'translateY(' + (-p * 8 - 6).toFixed(2) + '%)';
      });
      ticking = false;
    };
    window.addEventListener('scroll', function () { if (!ticking) { ticking = true; requestAnimationFrame(move); } }, { passive: true });
    move();
  }

  /* Count-up on headline figures. The real number is in the HTML; it only
     animates once it scrolls into view, and never with reduced motion. */
  if ("IntersectionObserver" in window && !reduce) {
    var counter = new IntersectionObserver(function (en) {
      en.forEach(function (x) {
        if (!x.isIntersecting) return;
        counter.unobserve(x.target);
        var el = x.target, full = el.textContent, m = full.match(/^(\d+)(.*)$/);
        if (!m) return;
        var end = +m[1], t0 = null;
        var tick = function (t) {
          if (t0 === null) t0 = t;
          var k = Math.min((t - t0) / 1200, 1);
          el.textContent = k < 1 ? Math.round(end * (1 - Math.pow(1 - k, 3))) + m[2] : full;
          if (k < 1) requestAnimationFrame(tick);
        };
        requestAnimationFrame(tick);
      });
    }, { threshold: 0.4 });
    document.querySelectorAll(".figures b").forEach(function (b) { counter.observe(b); });
  }

  /* Footer year ------------------------------------------------------------ */
  var year = document.getElementById('year');
  if (year) year.textContent = String(new Date().getFullYear());
})();
