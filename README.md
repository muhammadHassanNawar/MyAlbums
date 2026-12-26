<img src="MyAlbums/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-any.png" width="96" alt="My Albums app icon">

# My Albums

[![CI](https://github.com/muhammadHassanNawar/MyAlbums/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/muhammadHassanNawar/MyAlbums/actions/workflows/ci.yml)
![iOS 15+](https://img.shields.io/badge/iOS-15%2B-blue)
![Swift 6](https://img.shields.io/badge/Swift-6-orange)
![License: MIT](https://img.shields.io/badge/License-MIT-green)

A UIKit app for iPhone and iPad that shows the albums of your photo library and helps you keep them tidy. Your photos never leave the device.

## Screenshots

These were taken in an earlier version, with demo data. The first screen now shows a cover and a photo count for every album.

| Albums | Album | Search | Photo |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/profile.png" width="200" alt="List of albums with the owner's name and address"> | <img src="docs/screenshots/album.png" width="200" alt="Photos of an album in a grid"> | <img src="docs/screenshots/search.png" width="200" alt="Photos filtered by title"> | <img src="docs/screenshots/photo.png" width="200" alt="A single photo with share and close buttons"> |

## Features

- Your own and the system's albums, with cover, photo count and search
- A photo grid that loads only what is on screen, and a viewer with swipe, zoom, Live Photos, video and iCloud progress
- Create, rename and delete albums. Add, remove and reorder photos, with Undo
- Two columns on the iPad, with drag and drop from the grid to an album
- Demo albums that need no access to your photos, with an offline copy
- English and Arabic, Dark Mode, Dynamic Type and VoiceOver

## Getting started

You need **Xcode 27** and iOS 15 or later on the device or simulator.

```bash
git clone https://github.com/muhammadHassanNawar/MyAlbums.git
cd MyAlbums
open MyAlbums.xcodeproj
```

Xcode downloads the one package when the project opens. Choose a simulator and press **⌘R**.

**To try it with demo data**, tap **Explore the Demo** on the first screen, or choose **Demo Albums** in the **⋯** menu later.

**To run it on a device**, create the file `Config/Signing.local.xcconfig` with your own team. Git ignores this file.

```
DEVELOPMENT_TEAM = YOUR_TEAM_ID
```

You find the ID at [developer.apple.com/account](https://developer.apple.com/account) under **Membership details**.

## Architecture

MVVM, with an interactor for data and a wireframe for navigation.

```mermaid
flowchart LR
    View["View<br/>(view controller)"] -- user actions --> VM[ViewModel]
    VM -- "state (Combine)" --> View
    VM -- async/await --> Interactor
    VM -- navigation --> WireFrame
    Interactor --> Library["AlbumLibrary<br/>(protocol)"]
    Library --- PK[PhotoKitAlbumLibrary]
    Library --- Demo[DemoAlbumLibrary]
```

| Layer | Responsibility |
| --- | --- |
| **View** | Shows state and forwards user actions |
| **ViewModel** | Holds the state and logic of a screen. Does not import UIKit |
| **Interactor** | Loads and edits data through `AlbumLibrary` |
| **WireFrame** | Navigates to other screens |
| **Module** | Builds a screen and connects its layers |

**Why this architecture.** The screens have real logic: permissions, live library changes, editing with undo. Keeping that logic out of the view controllers makes it testable without a photo library. Because PhotoKit is behind one protocol, the same screens show the demo, the tests' data or the real library.

**Trade-offs.** Every screen needs several small types and protocols, and simple actions pass through more than one layer.

| Alternative | Why not |
| --- | --- |
| Plain MVC | The permission, change and editing logic would end up in the view controllers |
| MVVM only | View models would also navigate and talk to PhotoKit |
| Full VIPER | A presenter adds a layer that the view model already covers |
| SwiftUI | The project is a UIKit project, and the grid needs exact control over prefetching and batch updates |

```
MyAlbums
├── App            Start of the app, services and sample data for tests
├── Core
│   ├── Common       Shared states and views
│   ├── Diagnostics  Logging and crash counts
│   ├── Extensions
│   ├── Library      Albums and photos, from PhotoKit or the demo
│   ├── Network      Requests and errors
│   └── Storage      Offline copy
├── Modules        Welcome, Albums, AlbumPhotos, PhotoViewer and Privacy
└── Resources      Texts, assets, launch screen and Info.plist
```

## Photo library

- **Permission.** A first screen explains why the app needs access before the system asks. Full access shows everything. With limited access, a banner offers to share more photos. When access is denied, the app links to Settings and offers the demo. When it is restricted, the app explains that it cannot be changed.
- **Large libraries.** PhotoKit fetch results load details only when they are needed, and the app never copies them into arrays. `PHCachingImageManager` prepares the thumbnails around the visible area at the size of a cell, and requests are cancelled when a cell is reused. The viewer loads at most 4096 pixels on the long side.
- **Changes.** The app follows changes made in other apps. The grid updates only the cells that changed, so it stays where it is.
- **Editing.** Removing a photo from an album keeps it in the library. The app never deletes a photo.

## Demo and offline use

The demo uses [JSONPlaceholder](https://jsonplaceholder.typicode.com) and never touches your photos. A copy of the albums is kept for offline use and refreshed after 24 hours. When there is no connection, a banner says how old the copy is. The file has a version, so newer app versions can upgrade it. A damaged file is removed and downloaded again. Images use at most 100 MB and expire after 7 days.

| Endpoint | Returns |
| --- | --- |
| `GET /users/{id}` | The owner of the demo albums |
| `GET /albums?userId={id}` | The albums |
| `GET /photos?albumId={id}` | The photos of an album |

## Privacy

Your photos never leave the device. There are no accounts, ads, analytics or tracking. Logs contain error codes and counts, never album names or photo details. See the [privacy policy](docs/PRIVACY.md).

## Tests

Press **⌘U** to run everything.

- **MyAlbumsTests** covers the view models, screens, network, storage and editing. It uses mocks and needs no connection.
- **MyAlbumsUITests** walks through the app in the simulator.

The UI tests start the app with sample photos drawn by the app itself, so they need neither a server nor a photo library. They cover the main flows, Arabic, the system's accessibility audit and an album of 10,000 photos.

To take new screenshots, enable `SCREENSHOTS_DIR` in the scheme (**Test › Arguments › Environment Variables**) and run `ScreenshotUITests`.

**CI** runs SwiftLint, the build, the unit tests and the UI tests on every push and pull request to `main`. The performance and photo library tests are left out, because they need a prepared machine.

**SwiftLint** runs in strict mode with the rules in [.swiftlint.yml](.swiftlint.yml). There are no `disable` comments in the code. Run it with `swiftlint lint --strict`.

## Languages and accessibility

All texts are in a String Catalog, in English and Arabic, with the plural forms of both languages. The layout follows the reading direction. Controls have labels, buttons are at least 44 points high, and actions that need a gesture, such as zooming and reordering, are also VoiceOver actions.

## Known limitations

- The UI, accessibility, performance and photo library tests are written but have not been run yet, so there are no performance figures here
- Edits to the demo albums last until the app closes
- Undo is not offered after deleting an album
- Demo images can fail on networks that interfere with HTTPS
- The Arabic texts have not been reviewed by a second person

## Dependencies

[SDWebImage](https://github.com/SDWebImage/SDWebImage) loads and caches the demo images. Everything else uses the system's frameworks.

## More documents

[Improvement plan](docs/IMPROVEMENT_PLAN.md) · [App Store texts](docs/APP_STORE.md) · [Release checklist](docs/RELEASE.md)

## Use of AI

Large parts of the code, tests and documents were written with Claude, an AI assistant by Anthropic, under the direction of the author.

## License

[MIT](LICENSE)
