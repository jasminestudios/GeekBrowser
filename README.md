# GeekBrowser

A developer-focused iOS web browser, built in **SwiftUI** (iOS 16+). It is the
SwiftUI rewrite of the original UIKit/Storyboard **Swift-Browser** ("Geek
Browser"), carrying over its data layer and CLI tooling while replacing the
entire UI with idiomatic SwiftUI.

## Features

- **Tabbed browsing** on `WKWebView` with back/forward, reload, share, and
  swipe navigation; tabs persist and restore across launches.
- **Address bar** that searches or navigates, with **as-you-type suggestions**
  from open tabs, bookmarks, history, and the CLI command palette.
- **New-tab start page** with a grid of most-visited sites (from history).
- **Find-in-page** (`/term`) plus the native iOS find bar (Cmd-F).
- **Developer console** capturing `console.log/info/warn/error` from pages.
- **Ad blocking** via a compiled `WKContentRuleList` (toggle in Settings).
- **Private (incognito) browsing** — fully ephemeral, never written to disk.
- **Settings**: theme (system/light/dark), default search engine
  (Google/DuckDuckGo), desktop-site mode, ad blocking.
- **Favicons** in the title bar and tab strip.
- **Deep links** (`geekbrowser://open-url?url=…`, `open-text?text=…`) and a
  **Share extension** to open/search shared content.
- **Keyboard shortcuts** (iPad/Mac): Cmd-T / Cmd-W / Cmd-R / Cmd-L / Cmd-F.

## Architecture

```
GeekBrowserApp (@main, WindowGroup)
        │
   BrowserView ──────────────── BrowserViewModel (ObservableObject)
        │                          ├─ TabManager (normal)      ┐ ObservableObject
   Bars / Suggestions /            └─ TabManager (incognito)   ┘
   Console / NewTab / Settings           │
        │                          TabModel (ObservableObject)
   WebView (UIViewRepresentable) ──┘   owns WKWebView, KVO → @Published
        │
   Data layer (SQLite.swift): BrowserDatabase → Bookmark / History / Tab /
   CurrentTab / Favicon / Session / Metadata tables
```

- **State**: `ObservableObject` + `@Published` throughout (iOS 16 target).
- **Web**: each `TabModel` owns its `WKWebView`; `WebView` bridges it to SwiftUI
  and applies lazy loading + ad blocking on display.
- **Persistence**: SQLite via [SQLite.swift](https://github.com/stephencelis/SQLite.swift)
  (SPM). Schema ships as a bundled `browser.db` template, copied to Application
  Support on first launch. Incognito never touches the database.
- **CLI**: `InstructionParser` understands `:command` and `/find` inputs.

## Project layout

```
project.yml                 XcodeGen project definition (the .xcodeproj is generated)
GeekBrowser/
  App/                      @main entry
  Browser/                  BrowserView + BrowserViewModel
  Web/                      TabModel, WebView (WKWebView bridge)
  Tab/                      TabManager
  Bars/                     AddressBar / TitleBar / TabBar
  Suggestion/ TopSites/ Console/ Favicon/ Blocker/ Settings/ Search/ Instruction/
  Data/                     Database/ + Bookmark/ + History/ managers
  Util/ Extensions/ Models/ Resources/ (browser.db, blockerList.json)
ShareTo/                    Share extension
GeekBrowserTests/           Unit tests (isolated per-test DBs)
GeekBrowserUITests/         XCUITest flows (incognito, settings, console)
```

## Build & run

The Xcode project is generated from `project.yml` with [XcodeGen](https://github.com/yonyz/XcodeGen):

```sh
open GeekBrowser.xcodeproj     # build/run the GeekBrowser scheme
```

`GeekBrowser.xcodeproj` is committed for convenience, but it is generated from
`project.yml` by [XcodeGen](https://github.com/yonyz/XcodeGen). After adding or
removing source files, regenerate and commit it:

```sh
brew install xcodegen          # once
cd GeekBrowser
xcodegen generate              # rewrites GeekBrowser.xcodeproj from project.yml
```

## Tests

```sh
xcodebuild -project GeekBrowser.xcodeproj -scheme GeekBrowser \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test
```

43 tests: unit tests (parser, search, suggestions, bookmarks/history/tabs DB
round-trips, content-rule-list compile, console capture) each run against an
isolated temporary database, plus XCUITests that tap through incognito,
settings, and the console.

## Status & remaining work

The migration (skeleton → data → web core → shell → suggestions → settings →
deep links/share → console → ad block → incognito → find → keyboard shortcuts)
is complete. See `MIGRATION_PLAN.md` for the phase history.

Optional follow-ups: a full custom color-theme system (system light/dark already
works), per-window tab isolation for multi-window, favicon caching in
`FaviconTable`, and keyboard-shortcut/commands settings editors.
