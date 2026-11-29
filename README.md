# Musicless for iPhone

A native iPhone app (Swift, SwiftUI) that plays YouTube with the music removed. A voice-separation
model runs on the phone while the video plays, so you hear only the voices.

It is not on the App Store. You build it yourself with Xcode and your own Apple ID.

## Features

- Music removal while watching, in downloads, and in local video and audio files
- Search, channels, playlists, comments and related videos
- Optional sign-in: Home, Subscriptions, History, Watch later, and resuming where you stopped
- Background play, Picture in Picture, lock-screen controls and playback speed
- English and Arabic, including right-to-left layout

## What you need

- A Mac with **Xcode 26 or newer** (open it once after installing)
- **XcodeGen**: `brew install xcodegen`
- An **iPhone with iOS 17 or newer**, and a cable
- An **Apple ID**. With a free one the app stops opening after 7 days, until you build it again. With
  a paid developer account it lasts 1 year.

## Build and install

1. Get the code:
   ```sh
   git clone https://github.com/Omaralsaabi/musicless-ios.git
   cd musicless-ios
   ```
2. Run `./bootstrap.sh`. It checks Xcode and XcodeGen, creates `Config/Local.xcconfig`, downloads
   ONNX Runtime (184 MB, once) and writes `Musicless.xcodeproj`.
3. Fill in `Config/Local.xcconfig`. Git ignores it, so it stays on your Mac.
   - `DEVELOPMENT_TEAM`: your Team ID (Xcode → Settings → Accounts).
   - `BUNDLE_ID_PREFIX`: a prefix nobody else uses, such as `io.github.<your-github-name>`.
   - `PAID_TEAM`: `YES` with a paid developer account, otherwise `NO`.
4. Connect and unlock the iPhone, tap **Trust**, and turn on **Developer Mode** (Settings → Privacy &
   Security). If the switch is missing, connect the phone to Xcode once first.
5. Open `Musicless.xcodeproj`, choose your iPhone and press **Run** (⌘R).
6. Free Apple ID only: if the first launch says "Untrusted Developer", go to Settings → General →
   VPN & Device Management, trust your Apple ID, and open the app again.

On first launch the app downloads two voice models (about 17 MB each) from this repository's
[`models-v1` release](https://github.com/Omaralsaabi/musicless-ios/releases/tag/models-v1) and checks
their SHA-256 hashes. After that, music removal itself works offline.

To update, run `git pull && ./bootstrap.sh`, then build and run again.

## Troubleshooting

- **Signing errors:** check `DEVELOPMENT_TEAM`, and that your Apple ID is in Xcode → Settings → Accounts.
- **"Failed to register bundle identifier":** that id is taken. Change `BUNDLE_ID_PREFIX`.
- **The iPhone isn't listed:** unlock it, reconnect the cable, tap Trust, and check Developer Mode.

## Code

| Folder | What it holds |
|---|---|
| `App/` | The SwiftUI app |
| `Packages/MusiclessCore` | Music removal: audio processing, voice models, window separation |
| `Packages/MediaPipeline` | Media fetching, the fMP4 demuxer and the player |
| `Packages/YouTubeEngine` | YouTube requests, parsing, sign-in and the challenge solver |
| `tools/` | Setup and test-data scripts |

Test a package on the Mac with `swift test --package-path Packages/MusiclessCore` (or another package).
Tests that need the voice models or a test clip are skipped when those files are missing.
Development notes are in [`CLAUDE.md`](CLAUDE.md).

## Third-party code and models

Credits are in [`NOTICE.txt`](App/Resources/Licenses/NOTICE.txt), with the licence texts beside it.

This project is not affiliated with YouTube or Google. It is for personal use; you are responsible
for following YouTube's terms and the law where you live.
