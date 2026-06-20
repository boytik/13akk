# Football Swipe — Website

Legal and marketing pages for the **Football Swipe** app — a football career RPG
card game for iOS. You swipe cards left/right to make decisions, balance four
resources (Skill, Fame, Money, Morale) and rise from the street to the stadium
across five career stages.

## Files

```
Site/
├── index.html     // Landing page    → served at /
├── privacy.html   // Privacy Policy   → served at /privacy
├── support.html   // Support & FAQ    → served at /support
├── style.css      // Shared styles
└── img/           // (optional) screenshots for the landing page
```

Contact email throughout: `panayziiyiannis@outlook.com`.

## Hosting (Cloudflare Pages — recommended)

1. <https://dash.cloudflare.com> → **Workers & Pages** → **Create** →
   **Pages** → **Upload assets**.
2. Name the project (e.g. `football-swipe-site`) and drag in the **contents of this
   `Site/` folder** (the files and the `img/` folder, not the folder itself).
3. Deploy. You get a URL like `https://football-swipe-site.pages.dev`.

Clean URLs:

- `https://football-swipe-site.pages.dev/`
- `https://football-swipe-site.pages.dev/privacy`
- `https://football-swipe-site.pages.dev/support`

Any other static host (GitHub Pages, Netlify, Vercel) works the same way.

## Wiring the URLs into App Store Connect

- **App Store Connect** → Privacy Policy URL = `…/privacy`, Support URL = `…/support`,
  Marketing URL = `…/`.
- App bundle: `com.panayiotishadjiyiannis.footballswipe`
- Apple ID: `6782353227`

## Privacy disclosures reflected here

The privacy page covers what the app actually uses:

- **Local-only** game data, plus the optional **name and photo**, stored on device.
- **APNs + OneSignal** — push notifications, opt-in.
- **AppsFlyer** — install attribution (IDFA only with ATT consent).

> Note: Adapty (in-app purchases) is **not** currently used. If you add it — or any
> other service — later, update `privacy.html` and its "Last updated" date to match.

## Notes

- Fonts (**Fredoka**, **Nunito**) load from Google Fonts — no setup.
- Footer/fineprint states the app is independent and not affiliated with any club,
  league or governing body. Keep it.
