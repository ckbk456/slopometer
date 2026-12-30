# Updates and release identity

Implemented in 1.0.0. Slopometer updates itself with
[Sparkle 2](https://sparkle-project.org/documentation/) (pinned to 2.11.1), the
updater most directly distributed Mac apps use.

## Identity

| Item | Release | Debug (development) |
| --- | --- | --- |
| App bundle ID | `vn.infinitex.slopometer` | `vn.infinitex.slopometer.dev` |
| Widget bundle ID | `vn.infinitex.slopometer.widget` | `vn.infinitex.slopometer.dev.widget` |
| App Group | `5U4584QFCQ.vn.infinitex.slopometer` | `5U4584QFCQ.vn.infinitex.slopometer.dev` |
| Keychain service for tokens | `vn.infinitex.slopometer.github-token` | `vn.infinitex.slopometer.dev.github-token` |
| URL scheme | `slopometer://` | `slopometer-dev://` |
| Display name | Slopometer | Slopometer Dev |
| Signing team | `5U4584QFCQ` (Developer ID Application) | `5U4584QFCQ` (Apple Development) |
| Update feed | `https://updates.infinitex.vn/slopometer/appcast.xml` | same |

`project.yml` sets these per build configuration (`SLOPOMETER_*` settings); the
Info.plists and entitlements read them, and the code reads the App Group, URL scheme, and
Keychain service from the running bundle. Debug builds used the release identity until
the separate one was introduced (after 1.0.6). Sharing it let a development build's widget
registration shadow the installed release's widget: on 2026-10-27 the release widget would
not load because `chronod` still pointed `vn.infinitex.slopometer.widget` at a deleted
Debug build. A Debug build now starts with empty data and needs its own username and tokens.

Builds before 1.0.0 used `dev.slopometer.app`. macOS keeps preferences, the cache,
the App Group container, and Keychain items per identity, so 1.0.0 starts empty: the
username and tokens must be entered again. There is no migration; only development
builds ever used the old identity. Changing any value above after a public release
would strand every installed copy's data and widgets.

## Where releases live

One Cloudflare R2 bucket behind `updates.infinitex.vn` holds everything a release
publishes, under `/slopometer/`:

| Path | Purpose |
| --- | --- |
| `appcast.xml` | Sparkle feed listing every release |
| `Slopometer-<version>.zip` | Signed, notarized update archive for Sparkle |
| `Slopometer-<version>.dmg` | Notarized disk image for one release; the download site's button links to the current one |
| `Slopometer.dmg` | Copy of the latest disk image for older links, served with `Cache-Control: no-cache` |

The download site (`ckbk456/slopometer-site`, intended for `slopometer.infinitex.vn`)
hosts neither the feed nor the DMG; its release gate waits for the versioned DMG to exist
here, and each app release needs a site release that bumps the version the button names.

Downloads use a versioned file because a fixed "latest" name gets cached. After 1.0.2
replaced `Slopometer.dmg`, a browser kept handing out its cached 1.0.1 copy from the same
URL. A new URL per release makes that impossible; the versioned file never changes after
upload, so it can be cached forever. A GitHub release may mirror the DMG, but nothing depends on it.

## How an update arrives

`App/Updater.swift` starts Sparkle's standard updater at launch. Sparkle downloads the
appcast (a static XML file listing each release, its archive URL, release notes, and
an EdDSA signature), compares versions using `CFBundleVersion`, and shows its own
update alert. The archive's signature must match `SUPublicEDKey` in `App/Info.plist`,
and Sparkle validates the new app's code signature before installing it.
The sandboxed app installs through Sparkle's installer XPC service
(`SUEnableInstallerLauncherService` and the `-spks`/`-spki` mach-lookup entitlements);
it already has outgoing network access, so the downloader service stays off.

- **Release builds** check on Sparkle's default schedule (daily) without asking first;
  Settings › Updates › "Check for updates automatically" turns that off.
- **Debug builds** (`make run`, Xcode) default to no scheduled checks, so a published
  release does not offer to replace the build under test. "Check for Updates…" still
  works. Debug builds have their own bundle ID and preferences, so the toggle is saved
  separately for each.
- **Gentle reminders:** when a scheduled check finds a release, the app shows a Dock
  icon while Sparkle's alert is up, and the menu bar panel shows "Slopometer x is
  available". Clicking it brings the alert forward. Both clear once the alert is
  looked at or the update session ends.

Nothing installs without the person accepting the alert. The check sends Sparkle's
standard request (app version and macOS version in the user agent); system profile
sending is off.

### Signed feed (1.1.3)

`App/Info.plist` sets three more checks:

- `SURequireSignedFeed`: the appcast itself must carry a valid EdDSA signature, so someone
  who can change files on the download host cannot change what the update alert says or
  which release it names. If the signature is missing or wrong, the check fails. After 20 days of
  failed checks Sparkle offers updates from the feed again without its release notes or
  links; the archive's signature is still required.
- `SUVerifyUpdateBeforeExtraction` (required by the first): the archive's signature is
  checked before it is unpacked, not only before it is installed.
- `SUAllowsPackageUpdates` off: Slopometer never ships installer packages, so a feed that
  names one is refused.

`generate_appcast` signs the feed because the release it lists asks for one. The signature
covers the feed's exact bytes: never edit, reformat, or re-save `appcast.xml` after
signing; run `generate_appcast` again. Versions before 1.1.3 ignore the feed's signature
and update as before.

## Signing key

The EdDSA private key was generated on 2026-10-18 into the release machine's login
Keychain (Sparkle's `generate_keys`, account `ed25519`). It must be backed up
(`generate_keys -x <file>`, kept offline): without it, installed copies cannot accept
any future update, and since 1.1.3 no feed is accepted either (except through the 20-day
fallback above). The public key is in `App/Info.plist`. Sparkle's tools are in
`.build/SourcePackages/artifacts/sparkle/Sparkle/bin/` after `make resolve`.

## Releasing

### Branded disk image (1.0.2)

The direct-download image uses the website's liquid lettering, Slop Electric
colors and gauge icon in a 720 × 470-point Finder window. Drag the real app on
the left onto the real Applications link on the right, then open the installed
app from Applications. The background includes that instruction and points out
the menu bar. Both app and mounted volume carry the gauge icon. The artwork is
static; no installer code or Finder automation is involved.

Since 1.0.4 the layout keeps the install instruction ("Drag Slopometer into
Applications, then open it from there.") and both icons in the top ~330 points. A
DMG fixes the window's outer size, so when someone's Finder always shows the tab,
path and status bars, those bars crop the bottom of the art. The bottom band is
now decoration only. The background and volume-icon files also sit below the
window, so showing hidden files no longer covers the art.

The editable vectors, bundled font licenses, generated standard/Retina assets,
and layout contract live in [packaging](../../packaging/README.md). Regenerate
artwork with `make packaging-art`; normal builds use the checked-in outputs.
Build an image from an already-built app with `make dmg APP=/path/to/Slopometer.app
DMG=/new/path/Slopometer.dmg`. The command refuses to overwrite an existing image
and leaves the supplied bundle unchanged. Finder visual, accessibility and
drag-install checks remain in the consolidated manual guide.

For identity-signed apps, packaging checks the source signature and then mounts
the completed image read-only to verify the copied app with `codesign --deep
--strict`. This catches metadata changes that a notarized DMG alone does not
rule out. Do not add Finder extension-hiding metadata to the signed app bundle.

Releases are cut by hand on the release machine; there is no release job yet (see
[ROADMAP](../../ROADMAP.md)). From a clean checkout of merged `main`:

1. Archive Release with `CURRENT_PROJECT_VERSION` set to `git rev-list --count HEAD` and
   `SLOPOMETER_COMMIT` to the short commit, then export with Developer ID (team
   `5U4584QFCQ`). Check that the app, the widget, and Sparkle's helpers carry the
   Developer ID signature and the hardened runtime, and that no `get-task-allow`
   entitlement remains.
2. Notarize the app with `notarytool` (Keychain profile `slopometer-notary`, an App Store
   Connect API key) and staple it.
3. Run `make dmg APP=/path/to/stapled/Slopometer.app DMG=/new/path/Slopometer-<version>.dmg`
   to package the stapled app with the branded layout. Sign the image with
   Developer ID, then notarize and staple it.
4. Zip the stapled app with `ditto -c -k --sequesterRsrc --keepParent` as
   `Slopometer-<version>.zip`, put the release notes beside it as
   `Slopometer-<version>.html` and the published `appcast.xml` with them, and run
   `generate_appcast --download-url-prefix https://updates.infinitex.vn/slopometer/
   --embed-release-notes` on that folder. Then check the feed's signature with
   `sign_update --verify appcast.xml`.
5. Upload to the R2 bucket `slopometer-releases` under `slopometer/`, in this order so the
   feed never names a missing archive: the zip and `Slopometer-<version>.dmg` (both
   `Cache-Control: public, max-age=31536000, immutable`), then the same image again as
   `Slopometer.dmg` (`no-cache`) and `appcast.xml` (`public, max-age=300`). Download each
   back and compare checksums. Never re-upload a versioned file with different bytes; a
   fixed image is a new version.
6. Mirror the DMG on a GitHub release tagged `v<version>` at the release commit, as
   `Slopometer.dmg` so `releases/latest/download/Slopometer.dmg` keeps working.
7. Release the download site (`ckbk456/slopometer-site`): bump `release` in
   `tools/generate/build.mjs` and follow its `docs/deployment.md`.

The first public release baseline is recorded below. Subsequent release commits,
notes and DMG checksums are recorded in [GitHub releases](https://github.com/ckbk456/slopometer/releases).

| Version | Build | Commit | Published |
| --- | --- | --- | --- |
| 1.0.1 | 23 | `13a87fd` | 2026-10-20, the first public release |
