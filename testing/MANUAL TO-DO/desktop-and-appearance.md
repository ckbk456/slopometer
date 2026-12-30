# Desktop and appearance

## MVP app window: pending

- [ ] Launch via `make run`; first launch opens Settings when no username is set.
- [ ] Switch grid/columns/line, ranges, and averages; click a day to see its detail.
- [ ] Close and reopen the window from the menu bar; verify Quit exits the app.
- [ ] Inspect keyboard operation, VoiceOver, and light/dark contrast.
- [ ] At the minimum window width, controls stay on their rows and the grid has no empty
      gap below it for 30, 90, 180, and 365 days.
- [ ] Without a token, PRs opened / Authored PRs merged show the token explanation; Add
      Token opens Settings scrolled to the token field. Rejected or mismatched tokens show
      their own wording.
- [ ] Settings order: Username, Tokens (see 0.9.0 below), Daily goal, Timezone, Appearance,
      General, Updates, Uninstall, About, and a collapsed Advanced (1.1.0). Contributions can be selected
      without a token; PR choices and PR repositories are disabled. Counts and Daily
      target stay visible but disabled while the goal is off. Re-enabling restores
      the target and metric, except an unavailable parked PR goal uses Contributions.
- [ ] Type a daily quota target (for example 100); values outside 1–999 snap into range.
- [ ] (1.0.4; failed on 1.0.2) Type or paste letters into Daily target; they never appear,
      and pasting `4x2` leaves `42`. Clear the field and click elsewhere; the previous
      target comes back. The stepper still updates the field, including while typing.
- [ ] (1.0.4; failed on 1.0.2) Click into Daily target, scroll to Appearance, open the
      Accent swatch and a gradient color, then click the Settings window to close each.
      The form stays at Appearance (user-confirmed on a 1.0.4 Debug build). Repeat after
      typing into another text field, and check Tab and VoiceOver still reach Daily target.
- [ ] (1.0.4) Daily target matches the neighboring controls in light and dark mode, and is
      grayed out with Counts while the quota is off.

## App window polish (0.7.0): pending

- [ ] Focus the Username field, scroll Settings down, open Daily goal › PR repositories
      (with and without more than 8 repositories, so with and without the search field),
      then click elsewhere to close it. The form keeps its scroll position and the
      Username text is not selected. Repeat with each `?` popover.
- [ ] Each GitHub connections tier shows a one-line caption and a `?` button; each `?`
      (and the Timezone `?`) opens readable guidance, closes with Esc or a click outside,
      and is announced by VoiceOver as "About …". The fine-grained token link stays visible.
- [ ] Advanced holds InsecuSlopometer™; "Allow classic tokens" keeps its orange tint, is
      disabled while classic tokens are saved, and shows its note.
- [ ] Resize the window from 640×540 to full-screen height: columns and line charts fill
      the height smoothly without jitter; the grid grows with square cells and never
      overflows the width for 30, 90, 180, and 365 days. With the quota card, day detail, or
      notices showing, the chart keeps at least its minimum height and the tab scrolls.
- [ ] On macOS 26+: quota card, token explanation, day detail, tier badge, refresh and `?`
      buttons render as Liquid Glass, legible in light/dark and with Reduce Transparency
      and Increase Contrast. On macOS 14/15: the earlier gray cards and borderless buttons.
- [ ] Condensed wording reads clearly and still says which features need a token.

## GitHub connections (0.9.0): pending

- [ ] Settings shows no numbered markers and no GitHub heading. Username comes first: a row
      with the account's initial, @account, the connection wording, and sync status, then
      the username field. Tokens: one row per token (name, Fine-grained/Classic chip,
      standing line, Remove), then Add Token…, the creation link, and `?`.
      InsecuSlopometer™ is no longer here (1.1.0).
- [ ] Add Token… opens a sheet focused on the token field; Esc cancels; an empty token
      disables Add Token; a classic token with InsecuSlopometer™ off shows the refusal, which
      suggests a fine-grained token and does not name InsecuSlopometer™; a
      duplicate says it is already saved. The token value never appears afterwards.
- [ ] Add Token refuses text that is not a GitHub token, such as a word or a link, and says
      it wasn't saved or sent (1.1.3).
- [ ] The creation link (Settings and the Add Token sheet) opens GitHub's form with the
      name, a 90-day expiry, and Pull requests read-only filled in (1.1.3). "About tokens"
      says that this access includes the code changes in PRs, and nothing in it is cut off.
- [ ] Without a token, the dashboard's Add Token opens Settings with the sheet; with tokens,
      Review Tokens scrolls to the token list. Add Username focuses the username field.
- [ ] With a token saved, the username field is grayed out and reads "Using @owner from your
      fine-grained tokens"; removing every token makes it editable again with the earlier name.
- [ ] Connection wording is identical in the Activity badge, Settings summary, and the menu
      bar panel's account row: "Public profile (username only)", "Fine-grained tokens (N)",
      "Classic tokens (N)", or "Fine-grained + classic tokens (N)", counting only counted tokens.
- [ ] Clicking the Activity badge opens a popover listing each token's name, kind, and
      standing (counted, not counted with reason, or checking) with no secrets; "Manage in
      Settings" closes it and opens the token section. VoiceOver reads the badge as
      "Connection: …".
- [ ] The InsecuSlopometer™ switch turns classic tokens on and off; it is disabled while classic
      tokens are saved; scroll position stays put when `?` popovers or the sheet close.
- [ ] Light/dark, Increase Contrast, and macOS 14/15 versus 26+ rendering stay legible.

## Menu-bar metric icons (0.3.1): pending

Acceptance: on 2026-10-17 the user reported being happy with the fix and authorized
publication and merge. This is acceptance of the observed fix; the individual
checks below were not separately reported and remain pending.

- [ ] Without a quota, switch Contributions / PRs opened / Authored PRs merged and
      verify the badge shows the calendar / pull-request / merge icon with today's count.
- [ ] With a quota enabled, change its metric between PRs opened and authored PRs merged;
      the icon and count/target follow the quota even when the chart shows another metric.
- [ ] Disable the quota or remove its token; the badge returns to the selected metric.
      Missing data shows an en dash, never a fabricated zero.
- [ ] Hover the badge and inspect it with VoiceOver: the full metric and count are
      announced, including the quota target or "no data yet" when appropriate.
- [ ] Check all three icons in light/dark appearance and a selected menu-bar item,
      on Retina and non-Retina displays where available; verify crisp, compact shapes.

## Menu-bar panel (0.8.0): pending

- [ ] Clicking the badge opens a rounded panel (not a menu); the badge itself is unchanged.
- [ ] With a quota: caption "DAILY SLOP TARGET" with the quota metric's icon, count / target,
      "<unit> today in <scope>", status (Target reached / N to go / Coverage incomplete),
      and the tick meter agree with the dashboard's quota card.
- [ ] Without a quota: the selected metric's title, icon, and today's count; unknown
      shows an en dash, never zero.
- [ ] The last-7-days strip matches the dashboard (or medium widget) for the same metric,
      shows en dashes for unknown days, and is absent when all seven days are unknown.
- [ ] No username: the panel asks to open Slopometer and enter a username; its Open
      button and Open in the footer bring the window forward and close the panel.
- [ ] PR metric without a token: the headline explains the token requirement and the
      token notice is not repeated in the rows.
- [ ] Sync row shows "Syncing with GitHub…" while Refresh spins, then "Synced <time> ago";
      account row shows @login with the connection wording below it; notices are readable.
- [ ] ⌘R, ⌘O, and ⌘Q work while the panel is open; Refresh is disabled without a username.
- [ ] VoiceOver reads the headline (headline wording plus status), the meter's "N of M",
      each day tile, and the Refresh/Open/Quit buttons by name.
- [ ] Light and dark appearance, Increase Contrast, and Reduce Transparency stay legible.
- [ ] macOS 26 or later shows Liquid Glass buttons; macOS 14/15 show bordered buttons.
- [ ] A build from Xcode 16.4 (macOS 15 SDK, as in CI) compiles the non-glass path.

## Widget calendar and readable green (0.10.0): pending

- [ ] Large widget, Grid view: a weekday header row in the locale's order (Monday first in
      a Monday-first region), then 5 week rows with the current week last; tiles fill the
      height with even gaps and no empty band above or below; days after today are empty,
      unknown days show an en dash, today is outlined and its weekday bold. Footer reads
      "Last 5 weeks"; the Widgets tab's Window row says the same and its preview matches.
- [ ] Counts fit their tiles (including three-digit counts) and match the Activity tab for
      the same days and metric. The Activity tab's own grid is unchanged.
- [ ] Unfocused desktop widget (desktop not active): medium and large tiles from level 2 up
      show their number cut out and readable; low levels show a readable number; levels stay
      distinguishable; bars, line, and quota ticks stay visible. Repeat on a light and a dark
      wallpaper, and with a tinted/accented widget style if the system offers one.
- [ ] Light appearance: the green in the app (Target reached, Token badge, key icon, tiles,
      columns, segmented/toggle tint, the prominent Add Token button) reads as a darker green;
      dark appearance looks as before. Tile numbers are readable on every level.
- [ ] Menu bar panel over a busy or bright wallpaper, light and dark: background is mostly
      opaque (macOS 14–15 only after the translucent window change below), "Target reached", "Token", meter ticks, and 7-day tiles are readable; Increase
      Contrast and Reduce Transparency still look right.

## One registered build (0.11.1): pending

- [ ] With builds in two worktrees, `make run` in one prints "Stopped widget … from another
      build" for the other build's running widget extension (if any) and never stops a
      process under its own `Slopometer.app`; the desktop widget then follows this build.
- [ ] While another worktree's app is still running, `make run` warns "Still running, quit
      it first" and leaves that build registered.
- [ ] When the widget runs from a different version or build than the app that wrote the
      snapshot, it shows "Widget build differs from app. Reopen Slopometer." in each size;
      with matching builds, or a snapshot from before 0.11.1, no caption appears. The
      app's Widgets tab preview never shows it.

## Color themes (0.12.0): pending

- [ ] Settings › Appearance: each preset changes the Activity grid, columns, line, quota
      meter, tint, menu bar panel, Widgets tab previews, and desktop widgets together, in
      light and dark appearance.
- [ ] Slop Electric is the first preset and selected on a fresh install; Reset to Slop
      Electric restores it; no Slop Green preset is offered. A new widget placed before the
      app has run shows Slop Electric.
- [ ] Custom gradient: add up to 8 and remove down to 2 colors, edit by picker and hex,
      Reverse, Surprise Me; the caption switches to "Edited from …, not saved"; the choice
      survives relaunch.
- [ ] Clicking a gradient handle opens the color picker in a popover right under it (on a
      multi-display setup too); dragging inside it, the hue bar, and hex entry update the
      gradient and previews live; Remove Color sits in the same popover. Accent and Average
      line swatches open the same picker. The system color panel never appears.
- [ ] Dragging a handle left or right reorders the gradient; VoiceOver offers Move left/right.
- [ ] "Less activity" and "More activity" labels sit under the gradient's ends; buttons are
      titled (Add Color, Reverse, Surprise Me) and show tooltips.
- [ ] Save as New Theme names and selects a saved theme under "Your themes"; editing it
      shows Update "Name"; right-click Rename, Update with Current Colors, and Delete work;
      saved themes survive relaunch.
- [ ] Appearance System/Light/Dark switches the window, menu bar panel, and desktop widget
      (background included) at once; System follows the macOS switch again.
- [ ] The palette button on the dashboard opens Settings scrolled to Appearance.
- [ ] "Same colors in dark and light mode" off: light and dark edit separately and both previews and
      the real app follow the system appearance switch.
- [ ] Smooth mapping with Rainbow: neighboring counts get visibly different colors; 4 levels
      shows 4. Tile numbers stay readable on every color, including yellow.
- [ ] Gradient meter: ticks walk the gradient; targets over 20 show a gradient track.
- [ ] Advice captions appear for Rainbow (lightness) and a flat custom gradient (similar
      levels) and disappear for GitHub/Viridis.
- [ ] Accent text (Target reached, Token badge, "+N") stays readable with Halloween's
      yellow and Slop Electric's sky blue; warnings stay amber in every theme.
- [ ] Unfocused/tinted desktop widget ignores the theme and stays readable.
- [ ] A saved theme with its own dark colors shows light above dark in its tile, in both
      window appearances; a saved theme without them shows one strip.
- [ ] With separate dark colors, turning "Same colors in dark and light mode" on while
      editing Dark keeps the dark colors on screen for both appearances and notes that the
      light colors are kept (and the reverse while editing Light). Edit the shared colors,
      then turn it off: the set-aside side comes back and the edited colors stay on the
      side they came from. On a saved theme or preset the selection stays when the colors
      return to what was saved. The toggle sits on its own row without wrapping.
- [ ] VoiceOver names each preset and control; the selected preset is marked by more
      than color; Increase Contrast and Reduce Transparency remain legible.

## Release identity and updates (1.0.0): pending

- [ ] After `make run`, only the 1.0.0 build is registered: the widget gallery offers one
      Slopometer, and `slopometer://` links open it. Earlier `dev.slopometer.app` widgets
      are gone or show no data and must be re-added.
- [ ] The app starts empty (new identity): enter the username and tokens again; sync,
      the menu bar, and the widget work as before.
- [ ] Settings › Updates shows "Check for updates automatically" (off in Debug) and
      "Check for Updates…". In the published 1.0.1, checking reports that it is up to date,
      with no crash or hang.
- [ ] Settings › About and the menu bar panel read version 1.0.1.
- [ ] Downloading from `slopometer.infinitex.vn` gives a DMG that opens without a
      Gatekeeper warning; the app copied to Applications launches without one.
- [ ] Versioned download: the button fetches `Slopometer-<version>.dmg` for the current
      release, and after a browser has downloaded an older release, downloading again
      gives the new branded image with the new version.
- [ ] With the next release: 1.0.1 finds it, the alert shows release notes, Install
      relaunches into the new version, and data and widgets are kept.
- [ ] Signed feed (1.1.3): 1.1.2 updates to 1.1.3, and in 1.1.3 "Check for Updates…" says it
      is up to date, with no signature error.
- [ ] A scheduled check (release build) shows a Dock icon and the menu bar panel row
      "Slopometer x is available"; clicking the row brings the alert forward; both clear
      after the alert is dismissed.

## Open at login (1.0.0): pending

- [ ] Settings › General › "Open at login" is off on a fresh install. Turning it on adds
      Slopometer to System Settings › General › Login Items; logging out and in starts it
      in the menu bar without opening the window.
- [ ] Turning it off in System Settings is reflected by the toggle when the app comes
      back to the front; turning it off in the app removes the login item.
- [ ] If macOS asks for approval, the caption and "Open Login Items" appear and lead to
      the right System Settings page.
- [ ] A Debug build registers its own `.build` path; turn the toggle off before deleting
      a worktree, or the login item points at a missing app.

## Saved configurations (1.0.0): pending

- [ ] Activity › Configurations › "Save as New Configuration…" names and saves the current
      metric, repositories, chart, range, average, colors, and target; the menu then shows
      its name with a checkmark.
- [ ] Changing any of those marks it "(edited)"; "Update" saves the change; choosing it
      again discards the edit. Changing light/dark, timezone, or a widget does not mark it.
- [ ] Switching between two configurations changes the chart, colors, and quota (or turns
      the quota off and back on with the earlier target), the menu bar headline, and
      nothing in the Widgets tab.
- [ ] The menu bar panel shows a configuration row only when some are saved; it switches
      but does not offer save, rename, or delete.
- [ ] Rename and Delete work from the Activity menu; deleting the one in use keeps the
      dashboard as it is. Configurations survive relaunch.
- [ ] VoiceOver reads "Configuration: <name>" for both menus.

## Density and accessibility pass (1.0.0): pending

- [ ] Settings › Appearance › Density switches Comfortable/Compact at once: smaller
      controls and tighter spacing in the Activity tab, Settings, and the menu bar panel
      (narrower, shorter rows); widgets are unchanged; the choice survives relaunch and is
      not marked as a configuration edit.
- [ ] VoiceOver on a columns or line chart reads each day as "<date>: <n> <unit>" (today
      "so far") and average points as "<date>: average <x> <unit>".
- [ ] With Reduce Motion on, showing/hiding the quota's PRs and jumping to a Settings
      section happen without animation.
- [ ] VoiceOver does not read symbol names for token status icons, PR rows, or the widget's
      empty-state gauge.

## Timezone picker (1.0.0): pending

- [ ] Settings › Timezone shows "City · GMT±h" (for example "Ho Chi Minh · GMT+7") and opens a
      popover with the search field focused and the current zone scrolled into view.
- [ ] Typing "ho chi" (partial names), "asia", "Indochina", "+7", or "UTC+7"
      narrows the list; Return picks the first match; clicking a row picks it and closes.
- [ ] "Use This Mac's Timezone" appears only when the setting differs from the Mac's zone.
- [ ] Offsets show half hours (Kolkata GMT+5:30) and current daylight saving (New York).
- [ ] VoiceOver reads each row as city, region, offset and marks the selected one.

## Branded DMG and app icon (1.0.2): pending

- [ ] Before distribution, the app copied from the mounted final DMG passes
      `codesign --verify --deep --strict`; the app and DMG both pass stapler and
      Gatekeeper checks. Notarization alone does not establish payload integrity.
- [ ] Open a downloaded, notarized DMG on named supported macOS versions. Finder
      opens in icon view with a 720 × 470-point content area; the liquid title,
      arrow and footer fit without scrolling or a sidebar/toolbar obscuring them.
- [ ] On standard and Retina displays, the background is sharp and the gauge app
      icon and Applications folder align with the arrow; labels remain readable
      in light/dark appearance and when selected. The volume carries the gauge icon.
- [ ] Drag the real Slopometer app onto Applications, eject the image, and open
      the installed copy. The gauge icon appears in Finder/About, the app runs in
      the menu bar, and the signed app/widget identities and saved data persist.
- [ ] Keyboard and VoiceOver can select the real app and Applications link and
      complete installation without depending on text baked into the background.

## DMG safe area and hidden files (1.0.4): pending

- [ ] With Finder's tab, path and status bars all on (View menu), a fresh download of
      the 1.0.4 DMG shows the title, "Drag Slopometer into Applications, then open it
      from there.", both icons and their labels without scrolling; only the wave band
      may be cropped.
- [ ] With those bars off, the whole 720 × 470 background shows with no blank strip.
- [ ] With hidden files shown (⌘⇧.), `.background.tiff` and `.VolumeIcon.icns` are
      not drawn over the art; at most a scrollbar appears.

## Widget and background app: pending

- [ ] App runs from the menu bar without a Dock icon; the window opens on demand.
- [ ] With only one signed copy running, the app shows no widget notice and the widget
      shows data in each size (unsigned or duplicate copies are refused the App Group).
- [ ] Widget can be added to the desktop and Notification Center in each size.
- [ ] Small shows the headline and "Synced <time>"; medium shows 7 labeled day tiles;
      large shows a 5-week calendar for grid and the chosen 30 or 90 days for columns/line, with
      no average line. Footer age is left, window label right, and does not shift.
- [ ] The window toolbar's section switcher reads Activity, Widgets, Settings at the same
      size in Comfortable and Compact density. On macOS 26 it is a glass capsule whose
      selected pill follows the track's curve and slides between sections (no slide with
      Reduce Motion), with no second glass layer behind it; on macOS 14–15 it is the
      standard segmented control. VoiceOver reads it as "Section" and marks the selected one. The Widgets tab shows a Small,
      Medium, and Large section, each with a preview matching the desktop widget. Changing
      a size's headline, metric, view, or window updates only that size and its preview;
      changing the Activity tab's metric or view changes no widget. Quota headline without an active quota shows
      today's count; a PR metric without a token shows the token message in that size.
- [ ] No token (1.1.1): with only a username, PRs opened and Authored PRs merged are grayed out
      and cannot be chosen in the Activity, Widgets, and Daily goal metric pickers. A PR goal or widget
      kept from before says it needs a token, and Contributions can still be chosen.
- [ ] Calm notes (1.1.2): with only a username and a contributions goal, the menu bar panel shows
      no notes. With a PR goal it shows one gray "Daily goal paused: PRs need a token" row; Change
      opens Daily goal in Settings with the window closed, open on Activity, and already on
      Settings. The same note and button appear in Activity. Going offline and pressing Refresh
      still shows an amber triangle.
- [ ] Widget and goal metrics (1.1.1): with a PR goal and the Daily target headline, set a size
      to Contributions. It shows "contributions today so far" with no target, meter, or "Target
      reached", and the tab explains why. Set the goal's Counts to Contributions: the target returns.
- [ ] With the desktop widget unfocused (tinted), grid levels, today's outline, tiles,
      and the quota meter stay distinguishable.
- [ ] Widget matches the app's counts and shows snapshot age when the app is quit.
- [ ] Medium and large footers read "Synced <time> (2m ago)" or "(1h 05m ago)", the age advances each
      minute with the app quit, and a sync from an earlier day names that day.
- [ ] Unfocused desktop widget: medium tiles for the busiest days show their number cut
      out of the tile and readable; today's weekday label is bold in both renderings.
- [ ] Check Spaces, multiple displays, sleep/wake, and restart.
- [ ] Inspect density, contrast, and Reduce Motion.
- [ ] Test macOS 14 and other claimed supported versions on named targets.

Evidence: 2026-10-17, macOS 27.0.1, signed Debug build launched and quit cleanly by an
agent (no UI interaction). Every checklist item above remains pending.

## Chart annotations and quota icon (1.0.5): pending

- [ ] Grid: Mon/Wed/Fri row labels and month labels line up with their rows and weeks
      at 30, 90, and 365 days, and in a narrow window; no month label overlaps another
      or runs past the right edge.
- [ ] Grid key: Less to More swatches match the cells for both level and smooth color
      mapping; "Busiest day" matches the brightest cell; today's outline and a selected
      day's outline are distinguishable.
- [ ] Columns legend shows "Daily" with Less to More swatches, the dashed "7-day average"
      (or 30-day) only when the average is on, and "Today, so far" for the faded bar.
      Line legend shows the line color and the average.
- [ ] "N to go" on the quota card and in the menu bar panel uses the merge Octicon
      (or the quota metric's), legible in light and dark.
- [ ] With no saved configurations, Activity › Configurations shows the explanatory
      line above "Save as New Configuration…".

## Grid launch crash fix (1.0.6): pending

1.0.5 from the download site crashed before showing its window (EXC_BREAKPOINT in
`LayoutSubviews.selecting(indices:)` under `WeekGridLayout`, four reports on 2026-10-24,
macOS 27.0.1). The fix slices the layout's subviews with explicit `Range<Int>` values.

- [ ] The installed 1.0.6 disk-image build opens its window with the calendar grid
      selected, at 30, 90, and 365 days, with no new report in Console › Crash Reports.
- [ ] The desktop widget in grid style renders after 1.0.6 is installed.
- [ ] Check for Updates… on 1.0.5 offers 1.0.6 (only testable from a 1.0.5 that reaches
      its menu bar item; the window crash does not stop the updater).

## Separate development identity (after 1.0.6): pending

- [ ] With a release in `/Applications`, `make run` leaves it registered and running: the
      widget gallery offers both "Slopometer" and "Slopometer Dev", and
      `pluginkit -mAvvvD -i vn.infinitex.slopometer.widget` lists only the release.
- [ ] A release widget and a Slopometer Dev widget placed side by side each show their
      own app's data; syncing in one app does not change the other's widget.
- [ ] Clicking each widget opens its own app (`slopometer://` for the release,
      `slopometer-dev://` for the Debug build).
- [ ] The Debug build starts with no username or tokens; adding a token there does not
      add an item under the release's `vn.infinitex.slopometer.github-token` service.
- [ ] A Release export still has the bundle IDs, App Group, and URL scheme in
      [Updates](../../docs/logic/updates.md), and 1.0.6 installs update to it in place.



## Daily achievements — development build

- [ ] Check reached and unreached tiles, grid, columns, and line charts in light/dark
  and custom themes. Counts stay legible beside the checkmarks; selection and today
  remain distinguishable. Tooltips/VoiceOver give the original earned target.
- [ ] Add the Slopometer Dev widget in all three sizes. Confirm the quota headline's
  completion label/checkmark, plus historical marks, with no frame around the whole
  widget, menu panel, or quota card. Check tinted and unfocused desktop rendering.
- [ ] Cross the goal timezone's midnight with the app closed: yesterday's widget
  snapshot must not keep today's completion label. Reduce Motion needs no animation.


### Achievement color picker

- [ ] Automatic achievement border is on for existing themes. It follows Light/Dark
  without picking a color from the activity gradient or accent.
- [ ] Turn it off and edit the Achievement swatch by hue, brightness/saturation,
  and hex (Return to apply hex). The local popover stays beside its swatch.
- [ ] Start with the daily target/username focused, scroll to the swatch, open and
  dismiss it: no jump to those fields, text replacement, or stolen typing focus.
- [ ] Drag a color and immediately leave Settings; the draft persists. Switch
  Light/Dark editing, share/unshare palettes, save/update a named theme, and
  relaunch: achievement colors are preserved along with the existing colors.
- [ ] Reset to System; borders, badges, and completion labels return to neutral
  foreground. Check menu, quota card, calendar/grid, columns/line, and all widget
  sizes in full-color, tinted, and unfocused rendering. Numbers remain legible.


### Compact Colors rows and Activity screen

- [ ] Toggle Automatic accent color and Automatic achievement border repeatedly:
  the switch, swatch, help button, and rows below stay in place. Automatic dims and
  disables the swatch; manual enables the same picker without moving it.
- [ ] Open each (?) help beside sharing, gradient actions, Mapping, Target meter,
  the two automatic colors, and Average line. All former descriptions remain
  available; closing popovers does not steal text focus or scroll the form.
- [ ] With Contributions selected, PR wins never appear. Enable a contribution goal,
  Refresh, and confirm only its earned days have borders/checkmarks with contribution
  units and original targets. Repeat Grid/Columns/Line and narrow/wide windows.
- [ ] Contribution quota cards have no clickable PR count or evidence expander.
  Switching to a PR goal restores the exact PR list. Verify source labels, menu progress,
  and all widget sizes. A small quota widget works without a token regardless of its
  unused chart metric setting.
- [ ] In username-only mode, enable/disable a contribution goal, type/step its target,
  and test opt-in notification. PR choices/repositories stay gray, but the metric
  picker lets an existing unavailable PR goal switch to Contributions.
- [ ] Changes to repository/timezone settings never filter or move contribution wins.
  Switching between public/API calendars shows only the matching source's earned
  history; switching back restores it. PR wins retain their repository/timezone scope.
- [ ] Keep the app offline, change the goal, and verify no new achievement or notification
  appears until the correct source syncs. A missing today is unavailable, never zero.

## Translucent window — development build

- [ ] The window's layout is unchanged (toolbar section switcher, Activity header), but
      its background, title bar included, shows the desktop's colors through a sidebar-like
      material in Activity, Widgets, and Settings. Move the window over different
      wallpaper areas: the tint follows.
- [ ] Settings and Widgets: the material shows around the grouped sections; rows, captions,
      pickers, and the Appearance previews stay readable.
- [ ] Activity over a bright, a busy, and a dark wallpaper, light and dark appearance: the
      chart tiles, accent and achievement text, quota card, and notices stay readable.
- [ ] Clicking another app turns the background flat like a Finder sidebar; it returns on
      activation. Reduce Transparency makes it opaque; Increase Contrast stays legible.
- [ ] Menu bar panel on macOS 26+: no gray backing, the system glass panel; over a bright
      and a busy wallpaper the count, "Target reached", accent text, meter ticks, and 7-day
      tiles stay readable. If not, the backing comes back.

## Glass widgets (1.1.0)

- [x] macOS 26+, Icon & widget style Default: click the desktop. Every size keeps its theme
      colors and shows the wallpaper through glass, like Apple's Batteries widget.
      (User-confirmed on a 1.1.0 Dev build, macOS 27.0.1, dark appearance.)
- [ ] Over a bright, a busy, and a dark wallpaper, light and dark appearance: the count,
      captions, sync footer, and zero tiles stay readable.
- [ ] Appearance forced to the opposite of the system's: readable text, and some of the
      desktop still shows through.
- [ ] Focus another app, then try Clear and Tinted: the one-color rendering is unchanged.
- [ ] Reduce Transparency and Increase Contrast stay legible.
- [ ] A widget placed with 1.0.6 becomes glass after updating, without being re-added.
- [ ] macOS 14 or 15: the widget loads with its earlier background.

## Contributions first (1.1.0): pending

- [ ] Fresh install: Settings has no classic-token wording until Advanced, at the very
      bottom, is opened. Opening and closing Advanced works by mouse, keyboard, and VoiceOver.
- [ ] Upgrade with a classic token saved: the token still counts and reads "Classic",
      Advanced opens expanded, and the switch is on and disabled.
- [ ] Turning on the daily goal for the first time, with or without a token, counts
      Contributions. An existing PR goal keeps its metric and target after updating.
- [ ] Without a token, the username caption says private contributions count only if the
      GitHub profile shows them, and is not cut off at the minimum window width.
- [ ] Appearance previews and their tooltips say contributions, not PRs.
- [ ] No visible text, tooltip, notification, or VoiceOver label says "quota": menu bar
      panel, Activity, Settings, Configurations menu, Widgets tab, and all widget sizes.
