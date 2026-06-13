# GeekBrowser 마이그레이션 계획

> **Swift-Browser (UIKit + Storyboard, Swift)** → **GeekBrowser (SwiftUI, Swift)**
> 타깃: **iOS 16+** · 작성일: 2026-06-13 · 상태: 계획(코드 이동 전)

---

## 0. 사전 확인 (현실 점검)

- ⚠️ **Objective-C 코드는 없음.** 원본은 100% Swift(144개 파일), bridging header 없음.
  실제 작업은 **UIKit/Storyboard → SwiftUI 전환**임.
- 원본 UI는 **UIKit + Main.storyboard** 기반. `Settings`만 이미 SwiftUI.
- 거대 클래스 존재: `BrowserViewController` 2,293줄, `Tab` 1,409줄 → 분해 필수.
- 핵심 난점: **WKWebView에는 네이티브 SwiftUI 래퍼가 없음** → `UIViewRepresentable`로 감싸야 함.
- GeekBrowser는 빈 git 저장소(커밋 없음) → 신규 Xcode 프로젝트로 시작.

---

## 1. 목표 아키텍처

```
GeekBrowserApp (@main, WindowGroup)        ← Storyboard/SceneDelegate 대체
        │
   BrowserView (SwiftUI 루트)
        │
   ┌────┴───────────────────────────────┐
 BrowserViewModel (ObservableObject)   하위 SwiftUI 뷰
   - TabManager (정상/시크릿)            - UrlBarView / TitleBarView
   - 선택 탭, 워크스페이스 상태           - TabBarView / HelpBarView
        │                               - ConsoleView / SuggestionView
   TabModel (ObservableObject) ──▶ WebView(UIViewRepresentable → WKWebView)
        │
   Repository 레이어 (SQLite.swift 그대로 재사용)
   Bookmark / History / Tab / Favicon / Session ...
```

**상태관리:** iOS 16 타깃이므로 `ObservableObject + @Published` 사용.
(iOS 17로 올릴 수 있으면 `@Observable` 매크로 권장 — 보일러플레이트 감소.)

---

## 2. 파일 인벤토리 & 처리 방침

세 버킷으로 분류한다.

### 🟢 버킷 A — 거의 그대로 이식 (순수 로직 / WebKit·Foundation 기반)
UIKit 결합이 없거나 사소함. **로직 검증 후 복사.**

- **DB 레이어 전체**: `SQLiteDatabase`, `BrowserDatabase`, `SQLiteTable`, `*Table.swift`
  (Bookmark/History/Tab/CurrentTab/Favicon/Command/Session/Metadata)
- **데이터 매니저**: `BookmarkManager`, `BrowseHistoryManager`, `CommandHistoryManager`
- **검색엔진**: `SearchEngine`, `GoogleSearchEngine`, `DuckDuckGoSearchEngine`, `SearchEngineFactory`
- **Instruction/CLI 시스템**: `InstructionParser`, `InstructionExecutor*`, 각 `*Instruction.swift`
- **JS 브리지**: `*ScriptMessageHandler.swift` (WKScriptMessageHandler — SwiftUI에서도 동일)
- **다운로드**: `Download`, `DownloadQueue`, `OpenInHelper`
- **개발자도구**: `HttpLogger`, `HttpHeaders`, `ContentBlocker`
- **설정 저장**: `Settings`, `SettingsStorage`, `KeyCode`, `KeyShortcut`, `KeyboardShortcutSettings`
- **유틸/확장**: `String/Array/URLExtensions`, `NetworkUtil`, `Logger`, `Queue`, `Stack`, `DoublyLinkedListNode`, `ResourceBundle`, `URLShare`

> 주의: 이 중 일부는 `UIImage`/`UIColor`/`UIApplication`을 가볍게 참조함 → §4.6 디커플링 적용.

### 🟡 버킷 B — 어댑터로 감싸 재사용 (WKWebView 핵심)
로직은 유지하되 SwiftUI 경계용 래퍼 추가.

- `TabWebView` (WKWebView 서브클래스) → 유지하고 `WebView: UIViewRepresentable`로 노출
- `Tab` (1,409줄) → **`TabModel: ObservableObject`로 분해** (모델/상태) + WebView 바인딩 분리
- `TabManager` → `ObservableObject`화 (`@Published var tabs`, `selectedTab`)
- `TabOptimizer`, `TabConfiguration` → 그대로, 호출부만 조정
- `FaviconFetcher`, `DefaultFaviconFetcher` → 결과를 `UIImage` 대신 SwiftUI `Image`로 노출
- `ThemeManager`/`Theme`/`ColorScheme` → SwiftUI `Color` 기반 + `ObservableObject` 테마

### 🔴 버킷 C — 전면 재작성 (UIKit 뷰/뷰컨트롤러 → SwiftUI 뷰)
Storyboard·IBOutlet·UICollectionView·애니메이터는 SwiftUI 네이티브로 대체.

- `BrowserViewController` (2,293줄) → `BrowserView` + `BrowserViewModel`로 분해
- `SceneDelegate`/`AppDelegate`/`KeyResponderView` → `@main App` + `WindowGroup` + `.onOpenURL`
- 바: `UrlBar(View)`, `TitleBar(View)`, `TabBar(+Cell/Delegate)`, `HelpBar(View)` → SwiftUI 뷰
- 추천: `Suggestion*` (View/TableView/Cell/Delegate) → `List`/`LazyVStack`
- 탭/북마크/히스토리 목록: `TabManagementViewController`, `*CollectionViewCell/Delegate`, `*TableViewCell/Delegate` → SwiftUI `Grid`/`List`
- 콘솔 UI: `Console` → `ConsoleView` (`ConsoleObject` 모델은 재사용)
- 상단사이트: `TopSites*` → SwiftUI `LazyVGrid`
- 튜토리얼: `Tutorial*` (UIPageViewController) → SwiftUI `TabView(.page)`
- 애니메이션: `TabTransition`, `Animator`, `PullAnimator` 등 → SwiftUI `.transition`/`matchedGeometryEffect`로 대체(대부분 폐기)
- 키 단축키: `KeyCommands` → `.keyboardShortcut` / `commands {}`
- 버튼류: `ToggleButton`, `ToolbarButton` → SwiftUI `Button` 스타일

### ⚪ 정리(이식 안 함)
- `Settings/Deprecated/*` (구 설정 UI)
- `InstructionParser 2.swift` (중복 의심 — 사용처 확인 후 폐기)
- `Main.storyboard`, `LaunchScreen.storyboard` (SwiftUI `App` + 런치스크린 대체)
- 기존 SwiftUI `Settings*View`는 **그대로 이식** (소폭 정리만)

---

## 3. 단계별 실행 계획 (Phase)

각 Phase 끝에서 **빌드 + 수동 검증**. 원본을 참조용으로 두고 점진 진행.

| Phase | 내용 | 산출물 / 완료 기준 |
|---|---|---|
| **P0. 프로젝트 골격** | 새 Xcode 프로젝트(iOS 16, SwiftUI App), Podfile/SPM 의존성 이식, 폴더 구조, git 초기 커밋 | 빈 SwiftUI 앱 빌드·실행 |
| **P1. 데이터 토대 (버킷 A)** | DB 레이어 + 매니저 + 설정 + 인스트럭션 이식, 컴파일 통과 | 단위 테스트로 Bookmark/History/Parser 검증 |
| **P2. 웹뷰 코어 (버킷 B)** | `WebView` Representable + `TabModel`/`TabManager` ObservableObject화 | 단일 탭으로 URL 로드·뒤로/앞으로 동작 |
| **P3. 셸 UI (버킷 C)** | `BrowserView`, UrlBar, TitleBar, 탭바 SwiftUI 작성 | 주소 입력→이동, 탭 추가/전환/닫기 |
| **P4. 보조 화면** | 추천(Suggestion), 북마크/히스토리/탭 목록, 콘솔, 탑사이트 | 검색 추천·북마크·콘솔 명령 동작 |
| **P5. 설정·테마·단축키** | 기존 SwiftUI 설정 이식, Theme ObservableObject화, 키보드 단축키 | 다크모드·검색엔진·단축키 적용 |
| **P6. 멀티윈도우·딥링크·확장** | `WindowGroup` 세션 복원, `geekbrowser://` 스킴, ShareTo 확장 | 다중 창·공유시트→열기 |
| **P7. 마감** | 강제 언랩 제거, observer 정리, 회귀 테스트, 정리 | 릴리스 후보 |

---

## 4. 핵심 기술 결정

### 4.1 WKWebView 래핑
```swift
struct WebView: UIViewRepresentable {
    @ObservedObject var tab: TabModel
    func makeUIView(context: Context) -> WKWebView { tab.webView }
    func updateUIView(_ v: WKWebView, context: Context) { /* 상태 동기화 */ }
}
```
- WKWebView 인스턴스는 `TabModel`이 소유(SwiftUI 재생성에도 보존).
- 네비게이션/진행률/타이틀은 KVO 또는 `WKNavigationDelegate` → `@Published`로 브리지.

### 4.2 상태관리
- `BrowserViewModel`(루트), `TabManager`, `TabModel`, `ThemeManager`를 `ObservableObject`로.
- 환경 주입: `.environmentObject(...)` — 기존 싱글톤 남발을 DI로 개선.

### 4.3 멀티윈도우 / 워크스페이스
- `SceneDelegate` 세션 복원 → `WindowGroup` + `SceneSession`/`SceneSessionManager` 로직 재사용.
- 정상/시크릿 워크스페이스는 `BrowserViewModel`이 두 `TabManager` 보유.

### 4.4 테마
- `Theme`를 SwiftUI `Color`로 변환, `@Published var theme` + `.preferredColorScheme`.
- `UIColorExtensions`는 `Color` 확장으로 포팅.

### 4.5 영속성
- SQLite.swift 테이블 코드는 **변경 없이 재사용**.
- 단, 마이그레이션이 현재 **버전 불일치 시 DROP-ALL(파괴적)** → 점진 마이그레이션으로 개선 권장(P1).

### 4.6 UIKit 디커플링
- 로직 파일의 `UIImage`/`UIColor`/`UIApplication` 참조 분리:
  - 이미지 반환 타입을 데이터/`Image`로, 색은 모델값으로, `UIApplication.open`은 환경값(`openURL`)으로.

### 4.7 키보드 단축키
- `KeyCommands` → SwiftUI `commands {}` + `.keyboardShortcut`. 커스텀 매핑은 `KeyShortcut` 모델 재사용.

---

## 5. 리스크 & 완화

| 리스크 | 영향 | 완화 |
|---|---|---|
| `Tab`(1,409줄) 상태가 UI와 강결합 | 분해 난이도↑ | P2에서 모델/뷰 경계 우선 정의 후 점진 분리 |
| WKWebView 스냅샷 기반 탭 전환 애니메이션 | 재현 어려움 | SwiftUI 전환으로 **재설계**(원본 모방 X) |
| 멀티윈도우 상태 복원 회귀 | 데이터 유실 위험 | P6에서 별도 검증, 기존 DB 스키마 유지 |
| 강제 언랩(~185곳) 이식 시 크래시 전파 | 안정성 | 이식하며 `try!`→`do/catch` 전환(P7 집중) |
| 테스트 전무 | 회귀 감지 불가 | P1부터 순수 로직 단위 테스트 신설 |
| 의존성(SDWebImage/FavIcon 등) SwiftUI 적합성 | 빌드/표시 이슈 | SPM 전환 + favicon은 `AsyncImage`/`Image`로 대체 검토 |

---

## 6. 권장 시작점

1. **P0 + P1 먼저 진행** — 골격 + 데이터 레이어는 위험이 낮고 재사용률이 높음.
2. P2(웹뷰 코어)가 **전체의 핵심 기술 검증** — 여기서 패턴이 확정되면 나머지는 반복 작업.
3. 원본 Swift-Browser는 **삭제하지 않고 참조용**으로 유지.

---

## 7. 마일스톤 체크리스트

### 핵심 마이그레이션 (완료)
- [x] P0 신규 SwiftUI 프로젝트 빌드/실행 — `85f9a0e`
- [x] P1 DB·매니저·인스트럭션 이식 + 단위 테스트 — `514b760`
- [x] P2 단일 탭 URL 로드(WebView Representable) — `b2a3522`
- [x] P3 멀티탭 셸 UI(주소창/타이틀/탭바) — `7e87556`
- [x] P4 추천(북마크/히스토리/탭/명령) — `d63111f`
- [x] P5 설정·테마(다크모드)·웹 검색 — `5e4ff2d`
- [x] P6 딥링크 `geekbrowser://`·ShareTo 확장 — `e240f49`
- [x] P7 안정화(DB I/O 강제언랩 제거)·회귀 검증 — `c706a83`

### 폴리시 (완료)
- [x] P8 파비콘 + 데스크톱 모드 — `4e99f32`
- [x] P9 새 탭 시작 페이지(top sites) — `c93a08f`
- [x] P10 개발자 콘솔(JS console 캡처) — `8fc7e55`
- [x] P11 테스트 DB 격리(오염/플래키 수정) — `e19e1e2`
- [x] P12 광고 차단(WKContentRuleList) — `ba11738`
- [x] P13 시크릿 모드 UI — `5ee644c`
- [x] P14 XCUITest 타깃(상호작용 검증) — `644b52f`
- [x] P15 find-in-page(`/foo`) — `413ee05`
- [x] P16 매니저 connection `try!` 정리 — `87c6d60`
- [x] P17 시크릿 ephemerality(디스크 무흔적) — `ceebb95`
- [x] P18 하드웨어 키보드 단축키 — `b5aac80`

**상태:** 19개 커밋, 테스트 43개(40 유닛 + 3 UI) 그린. 멀티윈도우 창별 격리는
WindowGroup 다중 창은 지원하되 탭은 현재 공유 세션을 쓰며, 창별 격리는 향후 과제.

### 남은 선택 과제
- [ ] 전체 커스텀 색상 테마 시스템 (시스템 다크/라이트는 동작 중)
- [ ] 창별(per-scene) 탭 격리 — `@SceneStorage` + 매니저 지연 초기화
- [ ] 파비콘 FaviconTable 캐싱
- [ ] 키보드 단축키/명령 설정 편집기
