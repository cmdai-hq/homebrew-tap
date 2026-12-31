# cmdai-hq Homebrew tap

Homebrew formulae and casks for [cmdai-hq](https://github.com/cmdai-hq) projects.

## Busy Crew

[Busy Crew](https://github.com/cmdai-hq/busy-crew) shows your Claude Code and Codex sessions on a BUSY Bar's LED display. macOS only.

```sh
brew install cmdai-hq/tap/busy-crew
busy-crew install --address http://busybar.local --timezone Europe/Paris
```

After `brew upgrade busy-crew`, run `busy-crew install` again: it keeps your settings and restarts the collector. Before `brew uninstall busy-crew`, run `busy-crew uninstall`, which removes its LaunchAgents and Claude Code hooks; Homebrew cannot do this for you.

Report problems with Busy Crew itself in [its repository](https://github.com/cmdai-hq/busy-crew/issues), and problems with the formula here.

## Humanload (closed beta)

Humanload is a menu bar app for **Apple silicon Macs running macOS 26 (Tahoe) or later**.
You need a beta invitation to pair your Mac. The Collector sends Counts after pairing.
Your Evening note stays on your Mac unless you enable sync.

```sh
brew install --cask \
  cmdai-hq/tap/humanload
```

The cask installs the signed and notarized app from the Apple silicon DMG. Open **Humanload**
in **Applications** to finish setup and pair your Mac. The app checks for updates through Sparkle.

### Moving from the old formula

1. Before opening the app, check that all Counts have arrived, including today's. If the terminal
   Collector is paired, run `humanload uninstall` while online. Confirm revocation and keep local history.
2. Open Humanload. If offered, choose **Switch to App**. Pair again and choose **Only New Days**
   if your earlier days are already on the service.
3. Once the app works, run `brew uninstall --formula humanload` to remove the old binary.
   Manage the Collector from the app only. Running the old CLI after switching can break pairing.

### Removing the app

Choose **Remove Humanload** in the menu bar and finish removal while online to revoke the pairing
and remove the hooks and background jobs. Quit the app, then run `brew uninstall --cask humanload`.
