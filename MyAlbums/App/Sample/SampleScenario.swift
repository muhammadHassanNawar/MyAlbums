//
//  SampleScenario.swift
//  MyAlbums
//

#if DEBUG
import Foundation

/// Replaces the photo library with drawn sample photos, for UI tests, screenshots and
/// performance tests. It is not part of the release build.
///
/// Set the environment variable `SAMPLE_LIBRARY` to one of these values to use it.
enum SampleScenario: String {
    /// A few albums with drawn photos.
    case standard
    /// One album with 10,000 photos.
    case large
    /// The app starts for the first time, and the user allows access.
    case firstLaunch
    case denied
    case restricted
    case limited
    /// Loading fails until the user tries again.
    case failsOnce

    static var current: SampleScenario? {
        ProcessInfo.processInfo.environment["SAMPLE_LIBRARY"].flatMap(SampleScenario.init)
    }

    @MainActor
    func makeServices() -> AppServices {
        let settings = LibrarySettings(defaults: UserDefaults(suiteName: "Sample") ?? .standard)
        settings.source = self == .firstLaunch ? nil : .photos
        return AppServices(photoLibrary: makeLibrary(access: access),
                           demoLibrary: makeLibrary(access: .full),
                           settings: settings)
    }

    @MainActor
    private func makeLibrary(access: LibraryAccess) -> DemoAlbumLibrary {
        DemoAlbumLibrary(provider: SampleContentProvider(scenario: self),
                         mediaLoader: SampleMediaLoader(),
                         access: access,
                         supportsItemSearch: self != .large)
    }

    private var access: LibraryAccess {
        switch self {
        case .standard, .large, .failsOnce: return .full
        case .firstLaunch: return .notDetermined
        case .denied: return .denied
        case .restricted: return .restricted
        case .limited: return .limited
        }
    }
}

final class SampleContentProvider: DemoContentProviding, @unchecked Sendable {
    // Only the main actor's library calls the provider, one request at a time.
    private var shouldFail: Bool
    private let isLarge: Bool

    init(scenario: SampleScenario) {
        shouldFail = scenario == .failsOnce
        isLarge = scenario == .large
    }

    func loadContent(isRefresh: Bool) async throws -> (content: DemoContent, isOfflineCopy: Bool) {
        if shouldFail {
            shouldFail = false
            throw NetworkError.offline
        }
        return (isLarge ? Self.large : Self.standard, false)
    }

    /// Sample titles are not in the string catalog, because users never see them.
    private static let isArabic = Bundle.main.preferredLocalizations.first == "ar"
    private static let large = content([(isArabic ? "كل الصور" : "Everything", 10_000)])
    private static let standard = content([
        (isArabic ? "الجبال" : "Mountains", 24),
        (isArabic ? "البحر" : "Seaside", 12),
        (isArabic ? "أمسيات" : "Evenings", 18),
        (isArabic ? "رحلة الطريق" : "Road Trip", 9),
        (isArabic ? "أفكار" : "Ideas", 0)
    ])

    private static func content(_ albums: [(title: String, count: Int)]) -> DemoContent {
        var nextID = 0
        let albums = albums.enumerated().map { index, album in
            DemoContent.Album(id: index + 1, title: album.title, photos: (0..<album.count).map { number in
                nextID += 1
                return DemoContent.Photo(id: nextID,
                                         title: "\(album.title) \(number + 1)",
                                         url: URL(fileURLWithPath: "/sample/\(nextID)"))
            })
        }
        return DemoContent(owner: nil, albums: albums, savedAt: Date())
    }
}
#endif
