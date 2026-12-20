<p align="center">
  <img src="https://user-images.githubusercontent.com/274318/160160835-8684ad21-6ed7-456c-9a62-01afb807fa34.jpg" alt="Noods Radio" width="128" height="128">
</p>

<h1 align="center">Noods Radio</h1>

<p align="center">
  An iOS app for Noods Radio: browse shows, listen live, check the schedule and chat.<br>
  <sub>Independent project, not affiliated with the station.</sub>
</p>

> **Work in progress.** Built for personal use. Noods is an independent Bristol-based radio station broadcasting worldwide.

## Why this exists

This started before Noods had an official app, as a way to experiment with [UIKitPlus](https://github.com/markst/UIKitPlus). It has since grown into a native app with the station's shows, the live stream and the chat in one place, with background audio, lock-screen controls and a player that stays put while you browse.

<div align="center">

| Shows | Live | Schedule | Show detail | Player |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/images/shows.png" width="160" alt="Shows: a featured show with its tags above the series row"> | <img src="docs/images/live.png" width="160" alt="Live: what is on air now"> | <img src="docs/images/schedule.png" width="160" alt="Schedule: day pills and the on-air show"> | <img src="docs/images/detail.png" width="160" alt="Show detail with the mini player"> | <img src="docs/images/player.png" width="160" alt="Expanded player"> |

</div>

## Features

- **Shows:** horizontal rows for latest, featured, series, takeovers and residents. Tap a card for the show's description, tracklist and genres.
- **Live:** the show on air now, with a button that plays the Icecast stream. Metadata is updated without restarting the stream.
- **Schedule:** day pills for the coming week, with the on-air show marked.
- **Chat:** the Chatango room the Noods site embeds.
- **Player:** a mini player above the tab bar that expands to full screen, with 30 second skip and seek for shows. Background audio and lock-screen controls come from [`streamplayer-kmp`](https://github.com/markst/streamplayer-kmp).
- **Mixcloud and SoundCloud:** shows play from whichever service hosts them.

Not built yet: collection and resident rows are not tappable, and there are no per-genre lists (the panel has no endpoint for them).

## What's in the repo

| Path | What it is |
|---|---|
| `Application/` | `AppDelegate` (a UIKitPlus `BaseApp`) and `Info.plist`. |
| `Screens/` | `Root` (tab bar), `ShowsHome`, `Shows`, `Show Detail`, `Live`, `Schedule`, `Chat`, `Player`. |
| `Library/` | `Models`, `Services` (Moya `PanelApi`, `Repository`), `Player` (`PlayerModel`, stream resolvers), `GraphQL`, `Views`, `Extensions`, `Mock`. |
| `Tests/` | `UnitTests`, `ViewModelTests`, `ViewTests` (snapshots) and `UITests`. |
| `Packages/streamplayer-kmp` | Git submodule: the playback package. |
| `Packages/expandable-player` | The mini/expandable player SwiftUI package, vendored (it was previously an untracked worktree). |

Bundle identifier: `com.noodsradio.ios`. Requires iOS 16+.

## Building

Prerequisites: Xcode 26.

```sh
git clone --recurse-submodules https://github.com/markst/noods-radio-ios   # or: git submodule update --init
```

```sh
xcodebuild build -project noods-radio.xcodeproj -scheme NoodsRadio \
  -destination 'platform=iOS Simulator,name=iPhone 17'

# tests
xcodebuild test -project noods-radio.xcodeproj -scheme NoodsRadio \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

Some tests call the live panel API, and the schedule request alone can take 20 to 30 seconds.

## How it works

- **Data** comes from `panel.noodsradio.com` through Moya (`PanelApi`). Kirby's tag fields arrive as an array, an object or a string, so models decode them with `decodeStringList`. `shows-schedule.json` is slow and used by two tabs, so `SharedScheduleRepository` lets simultaneous callers share one request; nothing is cached afterwards.
- **Playback** goes through one `PlayerModel`, which owns the single `MediaPlayController`. `StreamResolver` turns a show into a playable URL: Mixcloud through its GraphQL endpoint (HLS), SoundCloud through the public [stream-resolver](https://nts-stream-resolver.vercel.app), and the live Icecast stream as is.
- **UI** is a SwiftUI `RootView` (tab bar and player overlay) hosted from the UIKitPlus app delegate. Show cards stay UIKitPlus views (`ShowCardView`) hosted in SwiftUI. Artwork loads through a cache keyed by the full URL.
- **Stack:** SwiftUI and UIKitPlus, MVVM, RxSwift, Moya, XCTest with RxBlocking, and snapshot tests.

Station names, logos and streams belong to Noods Radio.

## License

No licence has been chosen yet.
