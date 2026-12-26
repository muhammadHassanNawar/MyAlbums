# Improvement plan

Progress of the six phases. Statuses: Done, Partly, Open, Blocked. A requirement is only "Done" when a test or a check in the running app proves it.

## Baseline (26 December 2026, commit 8d19c20)

| Check | Result |
| --- | --- |
| Build | Succeeded, Xcode 27, iPhone 18 Pro Max simulator, iOS 27.2 |
| Build warnings | 1 ("Update to recommended settings") |
| Tests | 15 (14 unit, 1 UI): 15 passed, 0 failed, 0 skipped |
| SwiftLint | Not set up |

## Phase 1: Fix existing bugs

| # | Requirement | Status | Proof and notes |
| --- | --- | --- | --- |
| 1.1 | Cancelling a task cancels the request; Moya and Alamofire removed | Done | `RegressionTests.cancellingTaskStopsRequest` failed before the fix and passes after it. `URLSessionNetworkServiceTests` |
| 1.2 | Inline errors with explanation, next step and Try Again; banner when content exists | Done | `errorCanBeRetried`, `failedRefreshKeepsContentAndShowsBanner` |
| 1.3 | Errors are not lost behind another screen | Done | `RegressionTests.errorIsNotLostWhileAnotherScreenIsPresented` failed before the fix and passes after it |
| 1.4 | Different messages for offline, timeout, unreachable, TLS, server and other errors; none for cancellation | Done | `connectionErrorsAreToldApart`, `cancellationIsNotReportedAsNetworkError` |
| 1.5 | Image size follows cell size and screen scale | Done | Image address tests |
| 1.6 | Shared services injected at launch | Done | `AppServices`; no default service arguments are left |
| 1.7 | Forced HTTP/3 removed | Done | App loaded live data over ordinary HTTPS in the simulator. On 25 December the same network reset such connections, so the offline copy (2.3) and the demo message matter there |

## Phase 2: Functional and architectural improvements

| # | Requirement | Status | Proof and notes |
| --- | --- | --- | --- |
| 2.1 | Swift 6 language mode without warnings | Done | Built in Swift 6 mode, no concurrency warnings |
| 2.2 | The same demo user on every launch | Done | User 1 on every launch, seen in the app |
| 2.3 | Offline copy with indicator, size limit, expiry and failure handling | Done | `DemoContentProviderTests` |
| 2.4 | Swipe between photos, with neighbours loaded ahead | Done | `PhotoViewerTests` |
| 2.5 | Share the image instead of its address | Done | `PhotoViewerTests` |
| 2.6 | Cover and count on every album row | Done | Seen in the app with live data |
| 2.7 | Empty states for no albums and no results | Done | `showsEmptyState`, view model tests |
| 2.8 | Loading, empty, error and content tests for both view controllers | Done | `AlbumsViewControllerTests`, `AlbumPhotosViewControllerTests` |

## Phase 3: Real photo albums with PhotoKit

| # | Requirement | Status | Proof and notes |
| --- | --- | --- | --- |
| 3.1 | Permission flow for every access level | Written, build pending | `AccessTests`, `AlbumsViewControllerTests` |
| 3.2 | Browse and search user and smart albums | Written, build pending | PhotoKit code has no automated test without a simulator library |
| 3.3 | Fast grid for 10,000 photos | Written, build pending | Not measured |
| 3.4 | Viewer with iCloud progress, cancellation, Live Photos and video | Written, build pending | Not run with iCloud |
| 3.5 | Follow library changes live | Written, build pending | Covered through the demo library only |
| 3.6 | Create, rename, delete, add, remove, reorder, undo | Written, build pending | `AlbumsEditingTests`, `AlbumPhotosEditingTests` |
| 3.7 | Privacy: photos never leave the device | Written, build pending | First screen, Privacy screen, `docs/PRIVACY.md` |
| 3.8 | Tests through the AlbumLibrary protocol | Written, build pending | Unit tests written |

## Phase 4: Production quality

| # | Requirement | Status | Proof and notes |
| --- | --- | --- | --- |
| 4.1 | GitHub Actions | Written, build pending | Workflow has not run on GitHub yet |
| 4.2 | SwiftLint without warnings | Done | 0 violations in strict mode (SwiftLint 0.62.2) |
| 4.3 | UI tests that need no server | Written, build pending | UI tests written, not run |
| 4.4 | English and Arabic | Written, build pending | Catalog complete: 111 app texts and 2 system texts |
| 4.5 | Accessibility and audits | Written, build pending | Audits written, not run |
| 4.6 | Privacy manifest | Written, build pending | `PrivacyInfo.xcprivacy` |
| 4.7 | iPad, landscape and drag and drop | Written, build pending | Written, not run on an iPad |
| 4.8 | Versioned storage | Done | Done in 2.3, `DemoContent` version 2 with migration |
| 4.9 | Logging and diagnostics | Written, build pending | `Diagnostics`, `MetricsObserver` |
| 4.10 | Performance with 10,000 photos | Written, build pending | Tests written, no measurements |

## Phase 5: Documentation and repository

| # | Requirement | Status | Proof and notes |
| --- | --- | --- | --- |
| 5.1 | Screenshots and video | Open | Screenshots of the earlier version. No new ones or video, by decision of the owner on 26 December |
| 5.2 | README | Done |  |
| 5.3 | AI disclosure | Done | README |
| 5.4 | No personal Team ID | Done | `Config/Signing.xcconfig`. The old ID is still in the Git history |
| 5.5 | MIT License | Partly | The name of the copyright holder is a placeholder |
| 5.6 | Default branch | Blocked | Needs access to the GitHub settings |
| 5.7 | Old branches | Done | The three `Feature/` branches have no commits that `main` lacks. Removed after the merge |
| 5.8 | Description and topics | Open | See the final report |

## Phase 6: Release preparation

| # | Requirement | Status | Proof and notes |
| --- | --- | --- | --- |
| 6.1 | Version and build number | Done | 1.0 (1) |
| 6.2 | Release configuration | Partly | Not built in Release |
| 6.3 | Archive and validation | Open |  |
| 6.4 | Store descriptions in English and Arabic | Done | `docs/APP_STORE.md` |
| 6.5 | Privacy policy | Partly | `docs/PRIVACY.md`, contact email missing |
| 6.6 | Permission texts | Done | `InfoPlist.xcstrings` |
| 6.7 | Account and App Store Connect checklist | Done | `docs/RELEASE.md` |
