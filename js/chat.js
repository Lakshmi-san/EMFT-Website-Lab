/* EMFT — live chat, loaded only once a visitor asks for it.
 *
 * The chat is provided by Crisp. Nothing of Crisp's is fetched when a page
 * opens: the page carries only its own small launcher button. The first time
 * a visitor presses it they are told what starting a chat means, and only on
 * "Start chat" is Crisp's script loaded and their choice remembered. On later
 * visits the choice is honoured and Crisp loads with the page, so a reply from
 * the team can reach them even if they are not looking at the launcher.
 *
 * SETUP — paste the Website ID from app.crisp.chat (Settings > Website
 * settings > Setup instructions) between the quotes below. While it is empty
 * the launcher is not shown at all, so nothing is half-wired on the site.
 */
(function () {
  'use strict';

  var CRISP_WEBSITE_ID = '3a3a40c3-6ab6-4401-9f32-f324511f5a9c';
  var STORE = 'emft-chat-consent';

  var launch = document.getElementById('chat-launch');
  var panel = document.getElementById('chat-consent');
  if (!launch || !panel) return;
  if (!CRISP_WEBSITE_ID) return;            // not configured: leave it hidden

  var consented = false;
  try { consented = window.localStorage.getItem(STORE) === '1'; } catch (e) { /* private mode */ }

  var lang = function () {
    return (window.EMFT_I18N && window.EMFT_I18N.lang) || document.documentElement.lang || 'en';
  };

  var loaded = false;
  var load = function (openNow) {
    if (loaded) { if (openNow && window.$crisp) window.$crisp.push(['do', 'chat:open']); return; }
    loaded = true;
    window.$crisp = window.$crisp || [];
    window.CRISP_WEBSITE_ID = CRISP_WEBSITE_ID;
    // Crisp reads the locale once, before its script runs. Arabic gives the
    // chat window right-to-left layout and Arabic labels.
    window.CRISP_RUNTIME_CONFIG = { locale: lang() === 'ar' ? 'ar' : 'en' };
    if (openNow) window.$crisp.push(['do', 'chat:open']);
    var s = document.createElement('script');
    s.src = 'https://client.crisp.chat/l.js';
    s.async = true;
    s.onload = function () { launch.hidden = true; };   // Crisp shows its own bubble
    s.onerror = function () { loaded = false; launch.hidden = false; };
    document.head.appendChild(s);
  };

  var showPanel = function (show) {
    panel.hidden = !show;
    launch.setAttribute('aria-expanded', String(show));
    if (show) {
      var first = panel.querySelector('button');
      if (first) first.focus();
    }
  };

  launch.hidden = false;
  launch.addEventListener('click', function () {
    if (consented) { load(true); return; }
    showPanel(panel.hidden);
  });

  var start = document.getElementById('chat-start');
  var later = document.getElementById('chat-later');
  if (start) start.addEventListener('click', function () {
    consented = true;
    try { window.localStorage.setItem(STORE, '1'); } catch (e) { /* ignore */ }
    showPanel(false);
    load(true);
  });
  if (later) later.addEventListener('click', function () {
    showPanel(false);
    launch.focus();
  });
  document.addEventListener('keydown', function (event) {
    if (event.key === 'Escape' && !panel.hidden) { showPanel(false); launch.focus(); }
  });
  document.addEventListener('click', function (event) {
    if (!panel.hidden && !event.target.closest('#chat-consent, #chat-launch')) showPanel(false);
  });

  if (consented) load(false);
})();
