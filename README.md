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

If you already use the terminal Collector, [start with the migration steps](#moving-from-the-old-formula).
Homebrew won't transfer an existing pairing automatically.

Already using Humanload.app? [Update the installed app](#updating-the-app).

**Choose one installation method.** Open the signed DMG from your invitation
(`Humanload-X.Y.Z-arm64.dmg`, where `X.Y.Z` is the version) and drag Humanload into Applications,
or use the following command once your invitation confirms Homebrew is available.

```sh
brew install --cask \
  cmdai-hq/tap/humanload
```

Using the [full cask name](https://docs.brew.sh/Tap-Trust#installing-from-a-tap) trusts only this cask.
Both methods install the same signed and notarized app. For a first installation, open **Humanload**
in **Applications** to finish setup and pair your Mac.

### Updating the app

**Versions through 0.11.8 require one manual update.** Their updater cannot use the new
download filenames. Use the replacement steps below with the signed DMG from the beta team.

After pairing, both the DMG and Homebrew installs check for updates through Sparkle.
Choose **Check for Updates…** in the Humanload menu when available.

To update manually with a newer signed DMG from the beta team, choose **Quit Humanload**.
Open the new DMG, drag Humanload to **Applications** in the Finder sidebar and choose **Replace**.
Eject the disk image and reopen Humanload from **Applications**. Your pairing stays in place.
Skip the formula migration below. **Remove Humanload…** would revoke your pairing.

### Connecting your agents

Connecting Claude Code or Codex is optional. Humanload uses each client's default configuration.
Updating the app connects nothing. Look under **My agents** in the Humanload menu for detected
clients. Choose **Connect…** or **Sign In…** when offered, follow the browser prompts and restart
any open session of that client.

### Moving from the old formula

**On an Intel Mac, stop here.** The app requires Apple silicon. Keep your current installation
and contact the person who invited you before making any changes.

1. Install Humanload in Applications using the DMG or Homebrew above. **Leave the app closed.**
   If installation fails, keep the terminal Collector running.
2. After your last session of the day, check that all Counts have arrived, including today's changes.
   **Stop if anything is pending.**
3. If the terminal Collector is paired, run `humanload uninstall` while online.
   If it cannot revoke this Mac, answer **No** to removing it anyway and retry later.
   Answer **No** when asked to erase local data. Continue only after revocation is confirmed.
4. Open Humanload from Applications. Choose **Switch to App** if offered.
   Reopen the app if interrupted. Pair again and choose **Only New Days** if all earlier Counts
   have arrived. This skips the entire pairing day, including later activity.
   Sends resume with the next day (05:00 by default).
5. Once the app works, run `brew uninstall --formula humanload` to remove the old terminal binary.
   Keep `--formula` even if you installed the app from the DMG.
   Manage the Collector from the app only. Running the old CLI after switching can break pairing.

### Removing the app

Choose **Remove Humanload…** in the menu bar and finish removal while online.
This revokes the pairing and removes the hooks and background jobs. Homebrew alone cannot do this.
If removal fails, retry it before continuing. Once it succeeds, quit the app.

- Homebrew install — run `brew uninstall --cask humanload`.
- Manual install — move Humanload from Applications to the Trash.

Your local history stays on this Mac. Removing the app leaves agent connections in place.
Follow the separate instructions shown during removal to disconnect an agent.
