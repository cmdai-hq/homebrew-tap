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

If you use the terminal Collector, [follow the migration steps](#moving-from-the-old-formula)
before opening the app.

**Choose one installation method.** Open the signed DMG from your invitation and drag Humanload into
Applications, or install the same app with Homebrew. If Humanload is already in Applications, skip installation.

```sh
brew install --cask \
  cmdai-hq/tap/humanload
```

Using the [full cask name](https://docs.brew.sh/Tap-Trust#installing-from-a-tap) trusts only this cask.
Both methods install the same signed and notarized app. Open **Humanload** in **Applications**
to finish setup and pair your Mac. The app checks for updates through Sparkle.

### Moving from the old formula

1. Switch after your last session of the day. Check that all Counts have arrived, including today's.
   If the terminal Collector is paired, run `humanload uninstall` while online. Confirm revocation and keep local history.
2. If Humanload is missing from Applications, install it using the DMG or the Homebrew command above.
   Open Humanload and choose **Switch to App** if offered.
3. Pair again and choose **Only New Days**
   if your earlier days are already on the service. This skips the entire pairing day, including
   later activity. Sends resume with the next day (05:00 by default).
4. Once the app works, run `brew uninstall --formula humanload`. Keep `--formula` even if you
   installed the app from the DMG. It selects the old terminal binary for removal.
   Manage the Collector from the app only. Running the old CLI after switching can break pairing.

### Removing the app

Choose **Remove Humanload** in the menu bar and finish removal while online to revoke the pairing
and remove the hooks and background jobs. Quit the app. For a Homebrew install,
run `brew uninstall --cask humanload`. For a manual install, move the app to the Trash.
