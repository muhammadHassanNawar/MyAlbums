<img src="MyAlbums/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-any.png" width="96" alt="My Albums app icon">

# MyAlbums

An iOS app that shows a user's profile and photo albums. Open an album to browse its photos in a three-column grid, search them by title, then open one to zoom in or share its link.

It is a UIKit sample project built with **MVVM**, an **interactor** layer for data and a **wireframe** layer for navigation. **Combine** connects the view models to the views.

## Screenshots

| Profile | Album | Search | Photo |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/profile.png" width="200" alt="Profile with the user's name, address and albums"> | <img src="docs/screenshots/album.png" width="200" alt="Album photos in a grid"> | <img src="docs/screenshots/search.png" width="200" alt="Photos filtered by title"> | <img src="docs/screenshots/photo.png" width="200" alt="A single photo with share and close buttons"> |

## Features

- **Profile:** name, address and albums of a user picked at random on each launch
- **Album:** photo grid with search by title, ignoring upper and lower case
- **Photo:** pinch or double-tap to zoom, drag to move around, and share the link
- Pull to refresh, and a retry option when a request fails
- Dark Mode, Dynamic Type and VoiceOver labels

## Requirements

- Xcode 16 or later
- iOS 15 or later
- An internet connection

## Getting started

```bash
git clone https://github.com/muhammadHassanNawar/MyAlbums.git
cd MyAlbums
open MyAlbums.xcodeproj
```

Xcode downloads the packages when the project opens. Choose an iPhone simulator and press **⌘R**. To run on a device, first select your own team under **Signing & Capabilities**.

## Architecture

```mermaid
flowchart LR
    View["View<br/>(view controller + XIB)"] -- user actions --> VM[ViewModel]
    VM -- "state (Combine)" --> View
    VM -- async/await --> Interactor
    VM -- navigation --> WireFrame
    Interactor --> Network["NetworkServiceProtocol<br/>(Moya)"]
```

| Layer | Responsibility |
| --- | --- |
| **View** | Displays state and forwards user actions. Contains no business logic. |
| **ViewModel** | Holds the screen's state and logic. Does not import UIKit. |
| **Interactor** | Loads the data the screen needs. |
| **WireFrame** | Navigates to other screens. |
| **Module** | Builds a screen and connects its layers. |
| **Entity** | The models decoded from the API. |

Layers depend on protocols, so each one can be replaced by a mock in tests.

```
MyAlbums
├── App            App and scene delegates
├── Core
│   ├── Common     Shared state and views
│   ├── Extensions
│   └── Network    Endpoints, network service and errors
├── Modules
│   ├── Profile
│   ├── AlbumPhotos
│   └── PhotoDetails
└── Resources      Assets, launch screen and Info.plist
```

## Tests

Press **⌘U** to run everything.

- **MyAlbumsTests:** view models and the network layer. These use mocks and need no connection.
- **MyAlbumsUITests:** the full flow from profile to photo, against the live API.

To update the screenshots above, enable `SCREENSHOTS_DIR` in the scheme (**Test → Arguments → Environment Variables**) and run the UI test.

## Dependencies

Managed with Swift Package Manager.

| Package | Used for |
| --- | --- |
| [Moya](https://github.com/Moya/Moya) (built on Alamofire) | Network requests |
| [SDWebImage](https://github.com/SDWebImage/SDWebImage) | Loading and caching images |

## API

Data comes from [JSONPlaceholder](https://jsonplaceholder.typicode.com).

| Endpoint | Returns |
| --- | --- |
| `GET /users/{id}` | The user |
| `GET /albums?userId={id}` | The user's albums |
| `GET /photos?albumId={id}` | The album's photos |
