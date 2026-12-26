# MiAni

Personal, ad-free cross-platform anime tracker & player built with Flutter for **Android (`.apk`)** and **Web (PWA for iPhone Safari)**.

## Features

- **No ads, banners, or comments** — clean dark-first UI inspired by Anixart and jut.su.
- **Bilingual UI:** Russian (`ru`) by default with a `Русский / English` toggle in Settings. Prioritizes Russian titles/descriptions with fallback to original/English.
- **Isolated Accounts & Offline Mode:**
  - Google Sign-In via Firebase Authentication with strict per-`uid` Cloud Firestore isolation (`firestore.rules`).
  - Guest/offline mode with local cache + versioned JSON backup export/import.
  - 6 list tabs: Watching, Plan to Watch, Completed, On Hold, Dropped, Not Watching — remembers last episode, selected dub, and playback timestamp.
- **Dual Screenshot Search:**
  - **Frame Search (`trace.moe`):** gallery upload or Web clipboard paste -> `anilist_id`, episode, timecode, quick jump/add.
  - **Bulk List Import (OCR):** local Tesseract OCR (`rus+eng` traineddata bundled in `assets/tessdata/`) on both Android and Web (Tesseract.js WASM), noise cleanup & manual editor, batch Shikimori search, and bulk list assignment.
- **Catalog, Franchises & Ratings:** Shikimori + Jikan (MAL) + AniList GraphQL. Automatically groups franchise seasons/movies/OVAs via Shikimori's `/related` graph and aggregates scores into a 5-point scale with per-platform breakdown.
- **Player, Dubs & AniSkip:**
  - Kodik API by `shikimori_id` with dub switcher (including episode counts) above the player.
  - Isolated `StreamResolver` module prepared for a Cloudflare Workers proxy (`tools/stream_proxy/worker.js`).
  - Android: `media_kit` player with quality switching, brightness/volume/seek gestures, double-tap seek, and auto-next.
  - Web/Safari: HTML5 `<video playsinline>` for direct/proxied streams with CORS-safe `<iframe>` fallback.
  - AniSkip API v2 OP/ED skip overlay (with manual `+85s` fallback in the first 3 minutes) + opt-in auto-skip opening toggle.

---

## Setup Without a PC (GitHub Actions)

### 1. Enable GitHub Pages

1. Go to your repository **Settings -> Pages**.
2. Under **Build and deployment -> Source**, select **GitHub Actions**.
3. Every push to `main` automatically runs `.github/workflows/build.yml`, builds the Web PWA (`--base-href "/<repo-name>/"`), and deploys it to GitHub Pages.
4. On iPhone Safari, open your Pages URL -> **Share -> Add to Home Screen** to install MiAni as a standalone PWA.

### 2. Firebase & Google Sign-In Setup

1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Enable **Authentication -> Sign-in method -> Google**.
3. Create a **Cloud Firestore** database (Production mode).
4. Paste the contents of [`firestore.rules`](./firestore.rules) into **Firestore -> Rules** and publish. This guarantees strict per-user (`uid`) data isolation so friends' lists never mix.
5. Register two apps in Firebase **Project Settings**:
   - **Android app** with package name `app.miani.anime` (add your SHA-1 fingerprint if using release signing).
   - **Web app** (and add your `<username>.github.io` domain under **Authentication -> Settings -> Authorized domains**).

> Note: Until Firebase secrets are added, the app automatically runs in **Guest / Offline mode** using local storage and JSON backup.

### 3. GitHub Secrets

In your repository **Settings -> Secrets and variables -> Actions**, add any of the following secrets:

| Secret | Required | Description |
| --- | --- | --- |
| `KODIK_TOKEN` | For video | Kodik API token (can also be pasted temporarily in app Settings). |
| `STREAM_PROXY_URL` | Optional | Base URL of your Cloudflare Worker proxy (e.g. `https://miani-proxy.workers.dev`). |
| `FIREBASE_API_KEY` | For sync | Firebase Web/Project API key. |
| `FIREBASE_PROJECT_ID` | For sync | Firebase project ID. |
| `FIREBASE_MESSAGING_SENDER_ID` | For sync | Firebase sender ID. |
| `FIREBASE_AUTH_DOMAIN` | For Web sync | e.g. `your-project.firebaseapp.com`. |
| `FIREBASE_STORAGE_BUCKET` | Optional | e.g. `your-project.firebasestorage.app`. |
| `FIREBASE_APP_ID_ANDROID` | For Android sync | Firebase Android App ID. |
| `FIREBASE_APP_ID_WEB` | For Web sync | Firebase Web App ID. |
| `GOOGLE_WEB_CLIENT_ID` | For Android Google Sign-In | Web OAuth 2.0 Client ID from Firebase/GCP console. |
| `ANDROID_KEYSTORE_BASE64` | Optional | Base64-encoded `.jks` keystore for signed release APKs. |
| `ANDROID_KEYSTORE_PASSWORD` | Optional | Keystore password. |
| `ANDROID_KEY_ALIAS` | Optional | Key alias inside the keystore. |
| `ANDROID_KEY_PASSWORD` | Optional | Key password. |

If the keystore secrets are omitted, CI still produces a working release `.apk` signed with the debug key and uploads it to **Actions -> Artifacts (`miani-release-apk`)**. Pushing a tag like `v1.0.0` also attaches the APK to a **GitHub Release**.

### 4. Optional Cloudflare Worker Proxy

If Web/Safari hits CORS restrictions on Shikimori, Kodik, or direct video streams:

1. Deploy [`tools/stream_proxy/worker.js`](./tools/stream_proxy/worker.js) to Cloudflare Workers.
2. Save the Worker URL in the `STREAM_PROXY_URL` GitHub Secret (or enter it in **Settings -> Proxy URL** inside the app).

---

## Local Development

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test

# Build Web release
flutter build web --release

# Build Android APK with defines
flutter build apk --release --dart-define=KODIK_TOKEN=your_token
```
