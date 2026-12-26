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
| 2.1 | Swift 6 language mode without warnings | Open |  |
| 2.2 | The same demo user on every launch | Open |  |
| 2.3 | Offline copy with indicator, size limit, expiry and failure handling | Open |  |
| 2.4 | Swipe between photos, with neighbours loaded ahead | Open |  |
| 2.5 | Share the image instead of its address | Open |  |
| 2.6 | Cover and count on every album row | Open |  |
| 2.7 | Empty states for no albums and no results | Open |  |
| 2.8 | Loading, empty, error and content tests for both view controllers | Open |  |

## Phase 3: Real photo albums with PhotoKit

| # | Requirement | Status | Proof and notes |
| --- | --- | --- | --- |
| 3.1 | Permission flow for every access level | Open |  |
| 3.2 | Browse and search user and smart albums | Open |  |
| 3.3 | Fast grid for 10,000 photos | Open |  |
| 3.4 | Viewer with iCloud progress, cancellation, Live Photos and video | Open |  |
| 3.5 | Follow library changes live | Open |  |
| 3.6 | Create, rename, delete, add, remove, reorder, undo | Open |  |
| 3.7 | Privacy: photos never leave the device | Open |  |
| 3.8 | Tests through the AlbumLibrary protocol | Open |  |

## Phase 4: Production quality

| # | Requirement | Status | Proof and notes |
| --- | --- | --- | --- |
| 4.1 | GitHub Actions | Open |  |
| 4.2 | SwiftLint without warnings | Open |  |
| 4.3 | UI tests that need no server | Open |  |
| 4.4 | English and Arabic | Open |  |
| 4.5 | Accessibility and audits | Open |  |
| 4.6 | Privacy manifest | Open |  |
| 4.7 | iPad, landscape and drag and drop | Open |  |
| 4.8 | Versioned storage | Open |  |
| 4.9 | Logging and diagnostics | Open |  |
| 4.10 | Performance with 10,000 photos | Open |  |

## Phase 5: Documentation and repository

| # | Requirement | Status | Proof and notes |
| --- | --- | --- | --- |
| 5.1 | Screenshots and video | Open |  |
| 5.2 | README | Open |  |
| 5.3 | AI disclosure | Open |  |
| 5.4 | No personal Team ID | Open |  |
| 5.5 | MIT License | Open |  |
| 5.6 | Default branch | Open |  |
| 5.7 | Old branches | Open |  |
| 5.8 | Description and topics | Open |  |

## Phase 6: Release preparation

| # | Requirement | Status | Proof and notes |
| --- | --- | --- | --- |
| 6.1 | Version and build number | Open |  |
| 6.2 | Release configuration | Open |  |
| 6.3 | Archive and validation | Open |  |
| 6.4 | Store descriptions in English and Arabic | Open |  |
| 6.5 | Privacy policy | Open |  |
| 6.6 | Permission texts | Open |  |
| 6.7 | Account and App Store Connect checklist | Open |  |
