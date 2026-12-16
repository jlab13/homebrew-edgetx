# EdgeTX Companion for Apple silicon

A Homebrew tap with [EdgeTX](https://edgetx.org) Companion built natively for
Apple silicon (arm64), with the simulator of every radio EdgeTX supports.

```sh
brew tap jlab13/edgetx
brew install --cask jlab13/edgetx/edgetx-companion
brew upgrade --cask jlab13/edgetx/edgetx-companion
```

Requires an Apple silicon Mac with macOS 12 or later. Homebrew 7 trusts a cask
of a third-party tap that `brew install` names in full, so no `brew trust` is
needed.

Or download `edgetx-companion-<version>-arm64.dmg` from
[Releases](https://github.com/jlab13/homebrew-edgetx/releases) and drag the app
to Applications.

**First launch.** The app is signed ad hoc and not notarized by Apple, so macOS
refuses to open a downloaded copy at first. The Homebrew cask clears the
download's quarantine flag for you. From the DMG, either try to open it once,
then choose **Open Anyway** in System Settings → Privacy & Security, or run:

```sh
xattr -dr com.apple.quarantine "/Applications/EdgeTX Companion 3.1.app"
```

## What is built

For now the builds come from the branch
[`integration/companion`](https://github.com/jlab13/edgetx/tree/integration/companion)
of the fork [jlab13/edgetx](https://github.com/jlab13/edgetx). It is
upstream EdgeTX plus the changes proposed upstream in separate pull requests:

- a fix for native dialogs crashing and menu checkmarks disappearing on
  macOS 27 with decimal-comma locales (e.g. Ukrainian, German);
- a Ukrainian translation;
- a light/dark color scheme setting that follows the system by default.

Once these changes are merged upstream, the tap switches to
[EdgeTX/edgetx](https://github.com/EdgeTX/edgetx).

The version is EdgeTX's own (e.g. `3.1.0`) followed by the commit it was built
from, as in `3.1.0-262401d`.

## Building a release

Run the **Build Companion** workflow (Actions → Build Companion → Run
workflow), or:

```sh
gh workflow run build.yml -R jlab13/homebrew-edgetx \
  -f repository=jlab13/edgetx -f ref=integration/companion
```

It builds the WASM simulator modules of every radio in `fw.json` on Linux
runners, then Companion on a macOS runner with EdgeTX's own build actions
(Qt 6.9.3, SDL3 with sdl2-compat). Qt, SDL and rs-dfu come as universal
binaries, so `scripts/thin-dmg.sh` strips x86_64 from every file of the app
and re-signs it (about 40% smaller). The workflow then checks that the bundle
is arm64 only and holds the simulators, publishes `v<version>` with the DMG and updates
`Casks/edgetx-companion.rb`. With `publish` off it only leaves the DMG as a
workflow artifact.

The macOS runner is `macos-15` (arm64) by default. When GitHub has no arm64
runners to spare and drops the job from the queue, choose `macos-15-intel`
(`-f runner=macos-15-intel`): Apple's toolchain cross-builds the arm64 app
there just as well.
