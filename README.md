# cmdai-hq Homebrew tap

Homebrew formulae for [cmdai-hq](https://github.com/cmdai-hq) projects.

## Busy Crew

[Busy Crew](https://github.com/cmdai-hq/busy-crew) shows your Claude Code and Codex sessions on a BUSY Bar's LED display. macOS only.

```sh
brew install cmdai-hq/tap/busy-crew
busy-crew install --address http://busybar.local --timezone Europe/Paris
```

After `brew upgrade busy-crew`, run `busy-crew install` again: it keeps your settings and restarts the collector. Before `brew uninstall busy-crew`, run `busy-crew uninstall`, which removes its LaunchAgents and Claude Code hooks; Homebrew cannot do this for you.

Report problems with Busy Crew itself in [its repository](https://github.com/cmdai-hq/busy-crew/issues), and problems with the formula here.

## Humanload (closed beta)

The Humanload Collector counts the work of supervising Claude Code on your Mac. When you pair the Mac,
it sends Counts to `app.humanload.eu`. Your Evening note stays on the Mac unless you turn on note sync.

You need an invitation and macOS 26 (Tahoe) or later. Homebrew installs the command-line Collector.
The Apple silicon build has an ad hoc signature. The Intel build is unsigned. Neither Homebrew build
is notarized by Apple.

Use the full formula name so Homebrew trusts this formula alone.

```sh
brew install cmdai-hq/tap/humanload
humanload setup
```

If you skipped pairing during setup, run `humanload login` when you are ready. Sign in with your invited
address. Enter the connection code from your terminal on the **Pair this Mac’s Collector** page.

Use `brew upgrade humanload` for updates. Before `brew uninstall humanload`, run `humanload uninstall`
while online to revoke this Mac and remove the Claude Code hooks, both LaunchAgents and the Keychain key.

See the [installation guide](https://docs.humanload.dev/install-the-collector/) for the full walkthrough.
Report problems privately to the person who invited you.
