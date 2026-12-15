# 📻 Noods Radio

<img width=160 src="https://user-images.githubusercontent.com/274318/160160835-8684ad21-6ed7-456c-9a62-01afb807fa34.jpg">

Noods is an independent Bristol-based radio station broadcasting worldwide.

## 🚀 Stack

* Declarative UI with UIKitPlus
* MVVM for the presentation layer
* RxSwift
* Moya for the Network layer
* Unit Tests with XCTest, RxBlocking
* User flow UI testing
* Snapshot UI testing

## 📦 Local packages

* `Packages/streamplayer-kmp` is a git submodule (`git submodule update --init`).
* `Packages/expandable-player` is a git worktree of `https://bitbucket.org/markturnip/expandable-player.git` and is not tracked. Recreate it from an existing clone of that repo with:
  `git -C <expandable-player clone> worktree add --detach "$PWD/Packages/expandable-player" origin/main`
