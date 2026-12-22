# Top NotchSH

A terminal that lives in your Mac's notch. Press a shortcut from any app and a terminal drops down from the top of the screen. Press it again and it's gone.

<p align="center">
  <img src="docs/images/notch-open.png" width="760" alt="Top NotchSH open below the notch, showing a terminal with three tabs">
</p>

## Install

You need a Mac with Apple silicon (M1 or newer) running macOS 14 Sonoma or later.

1. Download the latest `TopNotchSH-<version>.dmg` from the [Releases page](https://github.com/harvmaster/top-notch.sh/releases/latest).
2. Open it and drag **Top NotchSH** into **Applications**.
3. Open Top NotchSH from Applications.
4. The welcome window shows the shortcut that opens the terminal. Press it to try it out.

The default shortcut is **⌃\`** (Control and the key above Tab). You can change it in the welcome window or in Settings.

<p align="center">
  <img src="docs/images/welcome.png" width="440" alt="The welcome window, showing the shortcut that opens the terminal">
</p>

## How it works

- **Open and close** the terminal with your shortcut, or click the notch.
- **It closes by itself** when you click into another app. Click the pin in the top-right corner to keep it open.
- **Settings** are in the menu bar icon (the terminal symbol near the clock).
- **Works without a notch.** On other screens, it drops down from the middle of the menu bar.

Everything else works like a normal terminal: it runs your usual shell (zsh by default) with your own setup.

## Features

- **Tabs.** Open as many as you like, drag to reorder them, and double-click to rename one. Tabs come back in the same folders after a restart.
- **Workspaces.** Group tabs into workspaces (for example "Work" and "Personal") and switch between them. A workspace can open in a set folder or run a command when a tab opens, like `ssh my-server`.
- **Alerts.** When a tab you're not looking at rings the bell or finishes a long command, the notch shows a small light so you know to check it.

  <img src="docs/images/notch-activity.png" width="440" alt="The closed notch with an orange bell, showing a tab needs attention">

- **Find** text with ⌘F.
- **Drop files** onto the terminal to paste their paths.
- **Pop a tab out** into its own window.
- **Make it yours.** Themes, fonts, cursor style, size, padding, see-through background, animation speed, and every shortcut.
- **Hide it from screen sharing** when you don't want your terminal on a call. Turn it on from the menu bar icon.
- **Updates itself.** You choose whether it asks first, installs automatically, installs only when you're not using it, or only checks when you ask.

<p align="center">
  <img src="docs/images/settings.png" width="620" alt="The Terminal page in Settings, with font, cursor and theme options">
</p>

## Keyboard shortcuts

| Shortcut | What it does |
| --- | --- |
| ⌃\` | Open or close the terminal (from any app) |
| ⌘T / ⌘W | New tab / close tab |
| ⌘⇧T | Reopen the last closed tab |
| ⌘1 … ⌘9 | Go to a tab |
| ⌘⇧] / ⌘⇧[ | Next / previous tab |
| ⌘⇧↓ / ⌘⇧↑ | Next / previous workspace |
| ⌘⇧P | Pin the terminal open |
| ⌘D | Move the tab into its own window |
| ⌘F | Find (⌘G / ⌘⇧G for next / previous) |
| ⌘= / ⌘- / ⌘0 | Bigger / smaller / normal text |
| ⌘⇧1 / 2 / 3 | Small / medium / large size |
| ⌘R | Fix keys and mouse that are acting strangely (see below) |
| ⌘⇧R | Reset the terminal fully and get a fresh prompt (see below) |
| ⌘← / ⌘→ | Jump to the start / end of the line |
| ⌥← / ⌥→ | Jump one word left / right |
| ⌘⌫ | Delete the whole line |
| ⌘L | Clear the screen |

You can change any of these in **Settings → Hotkeys**.

## Settings files

Your settings are saved as plain text files in `~/.config/top-notchsh/`:

- `settings.json`: all settings and shortcuts
- `workspaces.json`: your workspaces and tabs
- `displays.json`: which workspace each screen shows

You can edit `settings.json` by hand, and changes apply straight away. Anything you leave out uses the default. If you save a mistake while the app is running, it keeps your last working settings until you fix it. If it can't read the file when it starts, it renames it to `settings.json.invalid` and starts with the defaults.

## Updates

Top NotchSH checks for new versions here on GitHub. Choose what happens in **Settings → General → Updates**:

- **Ask before updating** (the default)
- **Install automatically.** This restarts the app, which stops anything running in it.
- **Install automatically when idle.** Waits until every terminal is at its prompt and you haven't typed for two minutes.
- **Check manually.** Use **Check for Updates…** in the menu bar icon.

Turn on **Try the beta** to get new versions before their full release. Betas download by themselves (unless you check manually), then install the way you chose above. If you turn it off, you keep the version you have until the next full release.

Your tabs reopen in their folders after an update.

## Troubleshooting

**The shortcut doesn't do anything.**
Another app, or macOS itself, might be using it. Top NotchSH warns you in Settings → Hotkeys when it can tell. Pick a different shortcut there.

**Moving the mouse prints strange characters, or the arrow keys or ⌃C stop working.**
A program probably closed without tidying up, for example when an SSH connection drops. Press **⌘R** to put the keys and mouse back to normal. Everything on screen stays as it is.

If that isn't enough, for example because the closed program's screen is still showing, press **⌘⇧R** for a full reset. It leaves that screen, puts the cursor and colours back to normal and gives you a fresh prompt. Your shell and its history are untouched, but anything on the closed program's screen is gone.

**A command says it isn't allowed to control another app, or to use the camera or microphone.**
macOS asks permission for Top NotchSH on behalf of the commands you run. Allow it in the prompt, or later in **System Settings → Privacy & Security**.

**The last line of text is hidden at the bottom.**
Increase the bottom padding in **Settings → Notch**. Built-in and external screens have separate settings.

## Uninstall

1. Quit Top NotchSH from the menu bar icon.
2. Drag it from Applications to the Bin (Trash).
3. To remove your settings too, delete the `~/.config/top-notchsh` folder.

## Support

If Top NotchSH saves you time, you can [buy me a coffee on Ko-fi](https://ko-fi.com/harvmaster).

---

## Contributing

Bug reports, ideas and pull requests are welcome. Please open an issue first for big changes, so we can talk about the approach.

### Building from source

You need Xcode 16 or newer and [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`). Xcode 26 and newer leave out the Metal compiler that SwiftTerm needs, so install it once with `xcodebuild -downloadComponent MetalToolchain`.

```bash
git clone https://github.com/harvmaster/top-notch.sh.git
cd top-notch.sh
xcodegen generate
open TopNotchSH.xcodeproj
```

The first time you build, Xcode asks you to trust SwiftTerm's build plugin. From the command line, pass `-skipPackagePluginValidation` instead:

```bash
xcodebuild -project TopNotchSH.xcodeproj -scheme TopNotchSH -skipPackagePluginValidation build
```

Development builds use the same settings folder as the release app. To keep them apart, set `TOPNOTCHSH_CONFIG_DIR` to another folder.

### Tests

```bash
# Unit tests
xcodebuild -project TopNotchSH.xcodeproj -scheme TopNotchSH -skipPackagePluginValidation test

# End-to-end check: drives the real app, then writes report.txt and screenshots.
# It takes over the keyboard for about a minute and uses a throwaway settings folder.
"<built app>/Contents/MacOS/Top NotchSH" --self-test /tmp/top-notchsh-check
```

The end-to-end check only exists in Debug builds. Add `--memory` to measure memory use, or `--screenshots` to retake the README images.

### How the code is organised

| Folder | What's in it |
| --- | --- |
| `App` | Starting the app and wiring everything together |
| `Notch` | The notch window, its animation, and one controller per screen |
| `Terminal` | Each terminal tab: the shell process, keys and scrolling |
| `Workspaces` | Tabs and workspaces, and saving them |
| `Input` | Shortcuts and the commands they trigger |
| `Settings`, `SettingsUI` | The settings model and the Settings window |
| `Updates` | Automatic updates (Sparkle) |
| `Windows` | Settings, welcome and pop-out windows |

Every action, whether from a shortcut, the menu or a button, is a `Command`, and `NotchCoordinator` carries them all out. All settings are one `Codable` value saved to `settings.json`.

Built with [SwiftTerm](https://github.com/migueldeicaza/SwiftTerm) and [Sparkle](https://sparkle-project.org).

### Making a release (maintainers)

GitHub Actions ([`ci.yml`](.github/workflows/ci.yml)) tests, builds, signs, notarizes and publishes the app:

1. **Betas:** change `MARKETING_VERSION` in `project.yml` to the next version, say `0.1.3`, and get it onto `main`. That publishes `v0.1.3-beta.1` as a GitHub pre-release. Every later push to `main` publishes the next beta, until 0.1.3 is released.
2. **Full release:** tag the commit with `git tag v0.1.3 && git push origin v0.1.3`. Don't create the tag on GitHub's Releases page: that publishes an empty release before the app is built.

After a full release, pushes to `main` are only tested until `MARKETING_VERSION` changes again.

Installed copies find updates through two feeds attached to the latest full release: `appcast.xml`, and `appcast-beta.xml` for copies with **Try the beta** turned on. Each beta replaces only the second one. Every beta updates to the full release, with or without that setting.

One-time setup: on GitHub, under **Settings → Environments**, create an environment named `release`, allow only the `main` branch and `v*` tags to use it, and add these secrets to it.

| Secret | Where it comes from |
| --- | --- |
| `DEVELOPER_ID_CERTIFICATE` | Your **Developer ID Application** certificate. In Keychain Access → My Certificates, export it as a `.p12` with a password, then copy it with `base64 -i <file>.p12 \| pbcopy`. |
| `DEVELOPER_ID_PASSWORD` | The password you gave that `.p12`. The certificate lasts a year; replace both secrets when you renew it. |
| `NOTARY_APPLE_ID` | The Apple ID (email address) of your developer account. |
| `NOTARY_PASSWORD` | An app-specific password for that Apple ID, from [account.apple.com](https://account.apple.com) → Sign-In and Security. Changing the Apple ID's own password revokes it. |
| `SPARKLE_PRIVATE_KEY` | The Sparkle update key: the contents of the file written by `generate_keys --account top-notchsh -x <file>`. |

Delete the exported files afterwards, but keep a backup of the **Sparkle update key** somewhere safe outside the repo: without it, installed copies can never be updated again.

`./scripts/release.sh` does the same build on your own Mac, without publishing it. It takes the certificate and the Sparkle key (named `top-notchsh`) from your Keychain; `--help` explains the rest. After a build, `generate_keys` is in `build/release/derived/SourcePackages/artifacts/sparkle/Sparkle/bin/`, and `generate_keys --account top-notchsh -f <file>` imports the key on another Mac.

## To do

- Split panes (several terminals side by side in one tab)
- Import colour themes from iTerm2 and Ghostty
- Test with more than one screen, and on macOS 14 and 15
- Show release notes in the update window
- A Homebrew cask (`brew install --cask top-notchsh`)

## License

[MIT](LICENSE) © Harvey Zuccon
