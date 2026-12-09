# NEALTH — Android APK (WebView wrapper)

**Package:** `com.nealth.app` · **Version:** 1.0 (versionCode 1) · **minSdk:** 24 (Android 7.0+) · **targetSdk:** 34
**Loads:** https://takumiren82-coder-friend-finder.chip-fighter.workers.dev

The app is a thin native WebView wrapper around the NEALTH website.
Because it loads the live site, any website update/fix appears in the app
automatically — users do NOT need to reinstall the APK when the site
changes. The APK only needs rebuilding if the site URL itself changes.

## What the app does

- Full-screen WebView with JavaScript, DOM storage and database enabled
  (login/details persist inside the app, same as in a browser)
- Media (video/sound) plays without requiring a tap first
- Microphone/camera support: the manifest declares `RECORD_AUDIO`,
  `MODIFY_AUDIO_SETTINGS` and `CAMERA`, and the WebChromeClient answers
  the page's permission requests — so the site's voice-note recording
  and call features can work inside the app once the user allows the
  Android runtime permission
- File upload works via the system file picker
- Android Back button navigates WebView history before exiting
- Links to the NEALTH host (and workers.dev generally) stay inside the
  app; truly external links open in the browser

## Rebuild

Run `bash build.sh` — it compiles, signs and verifies `NEALTH.apk` in
this folder using the saved signing keystore (kept privately, not in
this repository — future updates must be signed with the same key so
they install over the old version).

## Backup note (2026-12-10)

This folder is the full source of the APK wrapper, backed up here so it
can never be lost. The built `NEALTH.apk` binary itself is uploaded to
this repository separately (GitHub web upload), since binary files
cannot be pushed through the connector.
