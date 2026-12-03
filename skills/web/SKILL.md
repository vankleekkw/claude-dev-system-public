---
name: web
description: >
  Web and PWA development patterns. Load for: service worker strategies, PWA install
  and caching, iOS Safari quirks, single-file HTML architecture, CSS custom properties
  for theming, localStorage state management, mobile-first layout, or any project
  targeting phone browsers without a build step.
---

# Web & PWA Skill

## Service Workers

**Cache versioning strategy:**
- Bump the cache key string (e.g. `myapp-v16`) on every significant content change
- Old cache keys are deleted in the `activate` event — always filter out current key
- `skipWaiting()` + `clients.claim()` makes the new SW take over immediately

```js
const CACHE = 'app-v1'; // bump this on breaking changes
self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(FILES)));
  self.skipWaiting();
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(keys =>
    Promise.all(keys.filter(k => k !== CACHE).map(k => caches.delete(k)))
  ));
  self.clients.claim();
});
```

**Cache-first fetch (offline-first):**
```js
self.addEventListener('fetch', e => {
  e.respondWith(caches.match(e.request).then(r => r || fetch(e.request)));
});
```

**Force-refresh on devices:**
- Mac Safari: `Cmd+Shift+R` or Develop → Service Workers → Unregister
- iPhone PWA: remove from Home Screen and re-add (most reliable)
- iPhone Safari: Settings → Privacy → Manage Website Data → remove site entry

---

## iOS Safari Quirks

- **Input zoom:** Any `font-size < 16px` on an `<input>` triggers auto-zoom. Always set `font-size: 16px` minimum on form inputs.
- **PWA install:** Add `<meta name="apple-mobile-web-app-capable" content="yes">` and a `manifest.json` link for proper Home Screen install behavior.
- **Viewport:** Always include `<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">`.
- **Safe area insets:** Use `env(safe-area-inset-*)` for content near notch/home bar on modern iPhones.
- **Touch targets:** Minimum 44×44px for any interactive element.
- **`-webkit-appearance: none`:** Required to remove default iOS styling on buttons and inputs.

---

## Single-File HTML Architecture

When there's no build step and no dependencies, keep everything in one file:

```
index.html
├── <style>          — all CSS including custom properties, component styles
├── <body>           — markup only, no inline styles except dynamic values
└── <script>         — CONFIG constants → data arrays → render functions → init
```

**CONFIG block convention:** Put all tuneable constants at the top of `<script>` — dates, strings, palette arrays, storage keys. Makes hand-editing safe for non-technical future editors.

**Data-driven rendering:** Define content as arrays of plain objects/arrays, render with `forEach` + DOM methods. Avoids template drift when content is added.

---

## CSS Custom Properties for Theming

Define all colors as vars on `:root`, override on a theme class:

```css
:root {
  --bg: #0a0f2e;
  --text: #e8eaf6;
  --gold: #c9a84c;
}
body.light {
  --bg: #cfc8b2;
  --text: #1a1200;
  --gold: #7a4e00;
}
```

When a color must adapt per-player (user-chosen), store the raw hex and transform at render time — never store derived values:

```js
const PALETTE      = ['#4da6ff', '#e63946', ...]; // bright (dark mode)
const PALETTE_DARK = ['#1a5fa0', '#a01020', ...]; // deeper (light mode)
const _pmap = new Map(PALETTE.map((c, i) => [c, PALETTE_DARK[i]]));
function themeColor(hex) {
  return document.body.classList.contains('light') ? (_pmap.get(hex) || hex) : hex;
}
```

---

## localStorage State Management

**Key conventions:**
- Namespace keys to the app and version: `appname_state_v1`, `appname_setup_v1`
- Bump key version when the schema changes — don't migrate, let it reset cleanly
- Separate keys for separate concerns (setup config vs. game state vs. theme)

**Pattern:**
```js
function save(key, data) { localStorage.setItem(key, JSON.stringify(data)); }
function load(key)       { try { return JSON.parse(localStorage.getItem(key)); } catch { return null; } }
```

---

## Mobile-First Layout

- Design for ~390px viewport width (iPhone 14 Pro) as baseline
- Use `flexbox` for all interactive rows — avoid fixed pixel widths on content
- For button grids with variable player counts: `flex: 1 0 calc(25% - Xpx)` forces max 4 per row with natural wrapping
- Sticky headers: `position: sticky; top: 0; z-index: N` — test that it doesn't clip on scroll
- Avoid `vh` units for fixed UI chrome — use `dvh` or calculate manually for mobile browser chrome

---

## Routing: When to Load This Skill

| Situation | Notes |
|---|---|
| Adding/editing a PWA service worker | Cache versioning, fetch strategy |
| iOS input or layout bug | Check font-size, touch targets, -webkit-appearance |
| Theming with CSS custom properties | Color system, theme toggle, per-user dynamic colors |
| Single-file HTML project | CONFIG → data → render pattern |
| localStorage schema change | Key versioning, clean reset strategy |
| Mobile layout breaking at player counts | Flex wrapping, min-width, touch targets |
