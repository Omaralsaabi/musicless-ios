# Musicless for iPhone — Claude Code context

A native iOS app (Swift 6, SwiftUI) that plays YouTube with the music removed on the phone. It stands
alone: no other project is needed to build, run or test it. The YouTube code is ours to maintain.

## Rules

- **A googlevideo 403 is routine.** Recover by asking the next client for the same itags. Never retry
  the same URL.
- **Byte ranges go in a `Range:` header,** never a `&range=` query parameter.
- **YouTube client versions churn.** Check `ClientProfile.swift` against what YouTube's clients send
  now (yt-dlp tracks them), not memory.
- **InnerTube must run over HTTP/2.** Every API request logs its protocol; check that it says `h2`.
- **Single-slot caches evict themselves.** Walk the eviction timeline before adding "remember one
  thing" logic.
- **YouTube's AAC runs 38.9 ms late, undeclared.** The engine compensates (`YouTubeAudio.aacDelay`).
  Re-measure with `--delay-check` before changing it.
- **googlevideo nodes can be unreachable on one network and fine on another.** When media times out,
  check the assigned host before suspecting the code.
- **Separation speed is only measured on the iPhone.** The simulator uses the Mac's CPU.
- **Always pin the device:** `--device "$DEVICE_ID"` for `devicectl`,
  `-destination "platform=iOS,id=$IOS_UDID"` for `xcodebuild`.
- **Never commit device names, UDIDs, Team IDs, OAuth tokens or visitor ids.** Signing details live in
  `Config/Local.xcconfig` (gitignored). Logs show at most 10 characters of a visitor id, and never a
  token, code, client id or secret. Check the diff before committing.
- **Answer fixtures go through `AnswerScrubber`.** `fixturesCarryNoAddressOrVisitor` re-checks them.
- **The DSP golden fixtures are frozen.** The Swift DSP must stay within their tolerances, and the
  Separator must reach 35 dB SNR against `tools/reference_two_models.py`. Don't regenerate the
  fixtures from the Swift code they test.
- **Voice models are pinned by SHA-256** in `ModelStore.swift` and served from this repo's `models-v1`
  release. New models need a new release tag, new hashes, and the new URL in both
  `Config/Base.xcconfig` and `ModelStore.swift`.
- **Keep the licence texts** in `App/Resources/Licenses`; the code and models require them.

## Definition of done

- Zero warnings in Swift 6 mode with complete strict concurrency. Check the result bundle, not a log
  grep: `xcrun xcresulttool get build-results --path <bundle>` → `warningCount: 0`.
- `swift test` passes for every package you touched.
- The app installs and launches on the pinned iPhone.
- UI changes are checked in English and Arabic (right to left).

## Commands

```sh
# Ids, once per shell (never in committed files)
xcrun devicectl list devices                                       # CoreDevice id -> DEVICE_ID
xcodebuild -showdestinations -project Musicless.xcodeproj -scheme Musicless   # UDID -> IOS_UDID

./bootstrap.sh                                                     # after pulling or editing project.yml
swift test --package-path Packages/MusiclessCore                   # also YouTubeEngine, MediaPipeline

# Simulator
xcodebuild -project Musicless.xcodeproj -scheme Musicless \
  -destination "platform=iOS Simulator,id=$SIM" -derivedDataPath build \
  -resultBundlePath build/results/sim-$(date +%H%M%S).xcresult build

# iPhone
xcodebuild -project Musicless.xcodeproj -scheme Musicless \
  -destination "platform=iOS,id=$IOS_UDID" -derivedDataPath build -allowProvisioningUpdates \
  -resultBundlePath build/results/device-$(date +%H%M%S).xcresult build
xcrun devicectl device install app --device "$DEVICE_ID" build/Build/Products/Debug-iphoneos/Musicless.app
xcrun devicectl device process launch --device "$DEVICE_ID" --terminate-existing --console "$BUNDLE_ID"
```

- The iPhone must be unlocked to launch the app. Ending a `--console` launch also ends the app.
- `xcodebuild` refuses an existing `-resultBundlePath`; use a new name.
- Debug builds copy each log line to stdout as `[<category>] …`, which `--console` shows. Release
  builds need `--console-log`.
- In zsh, pass each launch flag as a separate word.
- To launch in Arabic, add `-AppleLanguages "(ar)" -AppleLocale ar_SA`. With `devicectl`, put `--`
  before the app's flags.

## Launch flags

| Flag | What it does |
|---|---|
| `--watch <id>` | Opens a video. Add `--up-next`, `--comments` or `--download` |
| `--search [<query>]`, `--search-more` | Searches, then loads two more pages |
| `--channel <id>`, `--playlist <id>` | Opens that page |
| `--settings`, `--downloads`, `--sign-in` | Opens that screen |
| `--file <name>` | Plays a file from the app's Documents folder |
| `--rtl` | Forces right-to-left layout |
| `--run-probe` | Device probe |
| `--download-models` | Downloads the voice models |
| `--benchmark`, `--benchmark-locked` | Separation benchmark; time it in a Release build |
| `--player-check`, `--resolve-check`, `--fetch-check` | Checks `/player` answers, video lookup and media fetching |
| `--solver-check` | Challenge solver timings |
| `--wall-check`, `--synthetic-wall` | Recovery when links stop working after 60 s |
| `--voices [<id>] [--voices-at <s>]` | Debug player. Add `--seek-check`, `--quality-check`, `--background-test` or `--system-check` |
| `--sync-check [<id>]`, `--delay-check [<id> …]` | Audio/video sync and AAC delay |
| `--history-probe <id>`, `--account-lists-check` | Signed-in checks (read only) |
| `--record-media`, `--record-answers` | Records test data to Documents |

The simulator has no Picture in Picture, so `--system-check` reaches 11/12 there at best.

## Test data (gitignored)

```sh
tools/fetch_onnxruntime.sh        # ONNX Runtime -> Packages/MusiclessCore/Vendor (bootstrap runs it)
MUSICLESS_LIVE_MODELS=1 swift test --package-path Packages/MusiclessCore --filter liveRelease  # -> .models
tools/separation_fixture.sh       # test clip and reference voices -> .fixtures (needs .models)
tools/solver_oracle.sh            # current YouTube player and expected answers -> .fixtures (needs node)
```

## Strings and branding

- After adding user-facing text, build, then run `tools/update_strings.py`. Add the Arabic in Xcode's
  string catalog, and finish with `tools/update_strings.py --check`.
- The branding follows musicless.ieasybooks.com. Use the colours, buttons and wordmark in
  `App/Sources/Design/Brand.swift`, not system colours, and check light and dark. Use
  `Brand.tracking` for letter spacing, and never on titles from YouTube: it breaks Arabic.
- The app icon is the site's, drawn by `tools/render_app_icon.swift`.

## Layout

`project.yml` is the XcodeGen spec; the `.xcodeproj` is generated and gitignored. Signing and version
settings go in `Config/*.xcconfig`, structural ones in `project.yml`. The app is in `App/` (debug
screens in `Sources/Debug/`). The three packages in `Packages/` build for iOS 17 and macOS 14.
