<div align="center">

<img src="App/Assets.xcassets/AppIcon.appiconset/icon_128x128@2x.png" width="128" alt="Slopometer app icon">

# Slopometer

**Your daily slop, quantified.** 🫠

A tiny Mac app that counts your GitHub contributions<br>
in the menu bar and on a desktop widget.

[![Latest release](https://img.shields.io/github/v/release/ckbk456/slopometer?color=4F46E5&label=release)](https://github.com/ckbk456/slopometer/releases/latest)
[![macOS 14 or later](https://img.shields.io/badge/macOS-14%2B-3B82F6?logo=apple&logoColor=white)](#-get-sloppy)
[![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)](#%EF%B8%8F-develop)
[![MIT License](https://img.shields.io/badge/license-MIT-DB2777)](LICENSE)

### [⬇️ Download for Mac](https://github.com/ckbk456/slopometer/releases/latest/download/Slopometer.dmg) &nbsp;·&nbsp; [🌐 Website](https://slopometer.infinitex.vn)

<img src="docs/images/hero.webp" width="840" alt="Slopometer's large, medium, and small desktop widgets, showing 42 contributions today and a daily target of 69">

</div>

🆓 Free and open source. 🙅 No sign-in. All it needs is a public GitHub username.

> [!NOTE]
> The name is a joke; the numbers should be precise. Slopometer does not detect
> AI-written code, judge code quality, or turn a count into a productivity score.

## 🚀 Get sloppy

1. 💿 Open [`Slopometer.dmg`](https://github.com/ckbk456/slopometer/releases/latest/download/Slopometer.dmg) and drag the app into Applications.
2. 👤 Launch it and type your GitHub username. It lives in the menu bar, with no Dock icon.
3. 🧩 Right-click the desktop, choose **Edit Widgets**, and add Slopometer.

Needs macOS 14 Sonoma or later, on Apple Silicon or Intel. Signed and notarized, and it
updates itself when you say yes.

## 📊 Slop, plated four ways

<table>
  <tr>
    <td width="50%" align="center"><img src="docs/images/grid.webp" alt="Contribution grid covering 90 days"><br>🟦 <b>Grid</b></td>
    <td width="50%" align="center"><img src="docs/images/columns.webp" alt="Column chart of daily contributions over 30 days"><br>📊 <b>Columns</b></td>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="docs/images/line.webp" alt="Line chart of daily contributions with a dashed 7-day average"><br>📈 <b>Line, with a moving average</b></td>
    <td width="50%" align="center"><img src="docs/images/menu-bar.webp" alt="Menu bar panel showing today's contributions and the last 7 days"><br>🔝 <b>Menu bar</b></td>
  </tr>
</table>

<sub>Pictures are the app's own views, rendered with sample data.</sub>

## ✨ What's on the menu

- 🎯 **Daily slop target:** pick a number and chase it, with an optional notification when you hit it.
- 🖥️ **Desktop widgets:** small, medium, and large, each with its own settings.
- 📅 **Ranges and averages:** 30, 90, 180, or 365 days, with 7- or 30-day averages.
- 💾 **Saved configurations:** switch between setups from the menu bar.
- 🌗 **Light, dark, or system:** plus optional launch at login.

### 🎨 Pick your slop color

<div align="center">
<img src="docs/images/themes.webp" width="840" alt="The large widget in all ten theme presets">

<sub>Slop Electric · GitHub · Vibe Coded · Rainbow · Sunset<br>
Ocean · Halloween · Mono · Viridis · Cividis</sub>
</div>

Or mix your own gradient of up to 8 colors and save it under your own name.

## 🔍 What it counts

| | 👤 Just a username | 🔑 With a read-only token (optional) |
| --- | :---: | :---: |
| Contributions | ✅ Public profile | ✅ Official calendar |
| Daily contribution target | ✅ | ✅ |
| PRs opened and merged, and daily PR targets | ❌ | ✅ |
| The exact PRs behind each count | ❌ | ✅ |
| Repository filter | ❌ | ✅ PRs only |

GitHub's contribution total covers commits, PRs, issues, reviews, and more. With just a
username, private contributions count only if your profile shows them. To count PRs in an
organization's private repositories, add one token per organization.

😌 Going without a token is the normal setup, so the app won't nag you about it. If you remove
your token, a daily PR target pauses until you add one again or switch it to contributions.

🔒 Tokens stay in your Mac's Keychain. There is no Slopometer server.

## 🧹 Uninstall

1. Open Slopometer › Settings › Uninstall › **Remove All Data…**. This deletes your tokens
   from Keychain and everything else the app saved, and lists the tokens it deleted.
2. Revoke those tokens on GitHub: [fine-grained tokens](https://github.com/settings/personal-access-tokens)
   or [classic tokens](https://github.com/settings/tokens). Deleting a token on your Mac
   does not stop it working on GitHub.
3. Quit Slopometer, move it from Applications to the Trash, and remove its widget from
   the desktop.

<details>
<summary>🗑️ Already put the app in the Trash?</summary>

<br>

Delete the tokens by hand: in Keychain Access, search for
`vn.infinitex.slopometer.github-token` and delete each item, or run this until it reports
that the item could not be found:

```sh
security delete-generic-password -s vn.infinitex.slopometer.github-token
```

Then delete `~/Library/Containers/vn.infinitex.slopometer` and
`~/Library/Group Containers/5U4584QFCQ.vn.infinitex.slopometer`, and revoke the tokens on
GitHub as above.

</details>

## 🛠️ Develop

Requirements: macOS 14+, full Xcode 16.4+ with Swift 6.1+, Python 3.9+, and
XcodeGen **2.46.0** for project regeneration. No GitHub token is needed to build
or inspect the sample-data preview. Dependency fetching requires internet access.

```sh
make setup      # check tools and fetch dependencies
make validate   # lint, docs check, tests, and build
make open       # open the project in Xcode
```

Run the `Slopometer` scheme in Xcode, or use `make run` to build a signed app and
launch it. Signing needs an Xcode account for the project team. Development builds are
named "Slopometer Dev" and keep their own data and widget, so they run alongside an
installed release. `make build` (unsigned) does not launch anything. The checked-in
Xcode project can be built without XcodeGen.

🧱 The stack is Swift 6, SwiftUI, AppKit, WidgetKit, Swift Charts, and SQLite through GRDB.
There is no application server or AI provider dependency.

## 🗺️ Project map

| | |
| --- | --- |
| 📐 [Spec](SPEC.md) | Product behavior and measurement definitions |
| 🎯 [Scope](SCOPE.md) | The first release and explicit exclusions |
| 🛣️ [Roadmap](ROADMAP.md) | Implementation order and completion gates |
| ⌨️ [Development](docs/DEVELOPMENT.md) | Command registry |
| 🏗️ [Architecture](docs/ARCHITECTURE.md) | Components and data flow |
| 🔧 [Tooling](docs/TOOLING.md) | Toolchain evidence |
| 📚 [Documentation index](docs/README.md) | Everything else |
| 🤝 [Contributing](CONTRIBUTING.md) | How to help, plus the [agent contract](AGENTS.md) |
| 🧪 [Manual testing](testing/MANUAL%20TO-DO/README.md) | Human checks |

## 📄 License

Slopometer is free and released under the [MIT License](LICENSE). Bundled
third-party components and their licenses are listed in
[third-party notices](THIRD_PARTY_NOTICES.md).
