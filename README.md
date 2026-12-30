# firefox-hide-topbar

hide firefox's top toolbar along with the vertical-tabs sidebar, and keep the condensed icon-strip sidebar without it auto-closing.

works on windows, linux, and macos. tested on firefox 155 through 162.

## what it does

two independent pieces you can use together or separately:

1. **`userChrome.css`** (profile folder): pressing `ctrl+alt+z` (or clicking the sidebar button) hides the entire top toolbar (address bar, menu, window buttons) along with the sidebar, leaving just the page. pressing `ctrl+alt+z` again brings both back. does nothing on horizontal-tabs setups.
2. **`autoconfig/`** (`mozilla.cfg` + `autoconfig.js`, install folder): in vertical-tabs "hide sidebar" mode, firefox normally closes the sidebar if you drag it narrower than `100px`. this keeps it open as the condensed icon strip instead, and remembers that state across `ctrl+alt+z` toggles and restarts. dragging past `100px` returns to the wide sidebar at whatever width you pick.

## prerequisites

turn on firefox's vertical tabs and hide-sidebar mode:

- right-click the toolbar -> customize toolbar -> turn on vertical tabs (or settings -> general -> browser layout)
- sidebar settings -> sidebar visibility -> hide tabs and sidebar (`sidebar.visibility` = `hide-sidebar`)

## install

### 1. hide the top toolbar (`userChrome.css`)

1. open `about:config`, accept the warning, search for `toolkit.legacyUserProfileCustomizations.stylesheets`, and set it to `true`.
2. open `about:support`, find profile folder, and click open folder.
3. create a folder inside it named `chrome` (all lowercase).
4. copy `userChrome.css` into that `chrome` folder.
5. fully quit and reopen firefox (reloading or opening a new window is not enough).

notes:
- on windows, make sure explorer did not save it as `userChrome.css.txt` (enable file name extensions in view -> show).
- always use `about:support` to locate the live profile rather than guessing from `profiles.ini`.

### 2. keep the condensed icon strip (`autoconfig/`, optional)

firefox autoconfig files live in the firefox install directory, so copying them requires admin/root privileges.

#### windows (administrator powershell)

```powershell
.\autoconfig\install.ps1
```

or copy manually into `C:\Program Files\Mozilla Firefox`:
- `autoconfig\mozilla.cfg` -> `C:\Program Files\Mozilla Firefox\mozilla.cfg`
- `autoconfig\autoconfig.js` -> `C:\Program Files\Mozilla Firefox\defaults\pref\autoconfig.js`

#### linux / macos

```bash
sudo ./autoconfig/install.sh
```

or copy manually into `/usr/lib/firefox` (linux) or `/Applications/Firefox.app/Contents/Resources` (macos):
- `autoconfig/mozilla.cfg` -> `<install-dir>/mozilla.cfg`
- `autoconfig/autoconfig.js` -> `<install-dir>/defaults/pref/autoconfig.js`

pass `FIREFOX_DIR=/path/to/firefox` (linux/macos) or `-FirefoxDir "D:\Firefox"` (windows) if firefox is installed somewhere else.

fully quit and reopen firefox after installing.

## how it works

- **`userChrome.css`** uses `:has()` on `#navigator-toolbox` watching `#sidebar-container[hidden]` (the element firefox toggles when hiding the sidebar), guarded so it stays inert unless `#tabbrowser-tabs` is inside `#vertical-tabs`. two extra rules preserve `#nav-bar` and `#urlbar[breakout-extend] .urlbar-input-container` height so the address bar dropdown stays below your input.
- **`autoconfig/mozilla.cfg`** patches `SidebarState.prototype` (loaded from `moz-src:///browser/components/sidebar/SidebarState.sys.mjs`):
  - wraps the `launcherDragActive` setter so drag-end runs under `always-show` rules, collapsing narrow drags (`< 100px`, `LAUNCHER_MINIMUM_WIDTH`) into the icon strip instead of closing, then saves the choice in `hideTopbar.iconStrip`.
  - supports both firefox <=161 (`updateVisibility`) and firefox 162+ (`applyLauncherVisibility` + `launcherExpanded` setter) so `ctrl+alt+z`, new windows, and session restore all return to the icon strip when `hideTopbar.iconStrip` is `true`.

## checking status and troubleshooting

- **verify autoconfig loaded:** open `about:config` and search for `hideTopbar.autoconfig.status`. it should show `hooked SidebarState v2 (<version>)` on firefox 162+ or `hooked SidebarState v1 (<version>)` on firefox <=161. if a future firefox update renames `SidebarState` internals, the script catches the error, writes the reason to that pref (and browser console `ctrl+shift+j`), and leaves firefox's sidebar stock.
- **firefox updates on windows:** major updates can sometimes remove custom files from `C:\Program Files\Mozilla Firefox`. if the icon strip stops working after an update, re-run `.\autoconfig\install.ps1` and restart firefox.
- **stuck with no toolbar:** press `ctrl+alt+z` to bring it back. if you are completely stuck, start firefox in troubleshoot mode by holding `shift` (windows/linux) or `option` (macos) while launching, which disables `userChrome.css`.

## uninstall

- **toolbar css:** delete `chrome/userChrome.css` from your profile folder and restart firefox.
- **icon strip autoconfig:**
  - windows (administrator powershell): `.\autoconfig\install.ps1 -Remove`
  - linux / macos: `sudo ./autoconfig/install.sh remove`
  - or delete `mozilla.cfg` and `defaults/pref/autoconfig.js` from the firefox install directory and restart firefox.

## license

mit, see [LICENSE](LICENSE).
