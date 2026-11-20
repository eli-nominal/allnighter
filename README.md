# Allnighter

A tiny macOS menu bar app that keeps your Mac awake, even with the lid closed,
so long-running work can finish overnight.

| Icon | Mode | `pmset` setting |
|------|------|-----------------|
| Moon (`moon.zzz`) | Off: normal sleep | `disablesleep 0` |
| Coffee cup (`cup.and.saucer.fill`) | On: never sleep | `disablesleep 1` |

## Requirements

- macOS 13 or later
- An administrator account
- Xcode Command Line Tools (`xcode-select --install`)

## Install

```bash
git clone https://github.com/randamit123/allnighter.git
cd allnighter
./setup.sh
```

`setup.sh` builds the app and installs, for the current user:

1. `~/Applications/Allnighter.app`
2. `/etc/sudoers.d/allnighter_<username>`, which lets you run exactly
   `pmset -a disablesleep 1` and `pmset -a disablesleep 0` without a password.
   You are asked for your password once, in a macOS dialog.
3. A LaunchAgent that starts the app at login and relaunches it if it quits.

Re-run `./setup.sh` after changing the code.

## Usage

Click the moon in the menu bar and choose **Locked In Mode (never sleep)**. The
icon turns into a coffee cup. To restore normal sleep, choose
**Clock Out (let it sleep)**. The menu always reflects the current setting,
including changes made outside the app.

> With sleep disabled, a closed laptop in a bag stays awake and warm. Turn it
> off when you no longer need it.

## Uninstall

```bash
./uninstall.sh
```

Removes the app, the LaunchAgent and the sudoers rule, and restores normal sleep.

## Development

```bash
./build.sh   # builds build/Allnighter.app and runs the self-test
```

The whole app is in `main.swift`, with no dependencies.

## License

[MIT](LICENSE)
