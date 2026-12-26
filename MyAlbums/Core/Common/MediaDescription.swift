//
//  MediaDescription.swift
//  MyAlbums
//

import Foundation

/// Describes an item in words, for VoiceOver and for the viewer's title.
enum MediaDescription {
    /// For example "Video, 12 seconds, March 3, 2026 at 10:00 AM".
    static func label(for item: MediaItem) -> String {
        [typeName(of: item), item.title, item.creationDate.map(longDate)]
            .compactMap { $0 }
            .joined(separator: ", ")
    }

    static func typeName(of item: MediaItem) -> String {
        switch item.kind {
        case .photo:
            return String(localized: "Photo")
        case .livePhoto:
            return String(localized: "Live Photo")
        case .video(let duration):
            let length = Duration.spoken(duration)
            return String(localized: "Video, \(length)")
        }
    }

    static func title(for item: MediaItem) -> String {
        item.title ?? item.creationDate?.formatted(date: .abbreviated, time: .shortened) ?? typeName(of: item)
    }

    private static func longDate(_ date: Date) -> String {
        date.formatted(date: .long, time: .shortened)
    }

    /// Lengths of videos.
    enum Duration {
        /// For example "1:05".
        static func short(_ duration: TimeInterval) -> String {
            format(duration, style: .positional, padding: .pad)
        }

        /// For example "1 minute, 5 seconds".
        static func spoken(_ duration: TimeInterval) -> String {
            format(duration, style: .full, padding: .default)
        }

        private static func format(_ duration: TimeInterval,
                                   style: DateComponentsFormatter.UnitsStyle,
                                   padding: DateComponentsFormatter.ZeroFormattingBehavior) -> String {
            let formatter = DateComponentsFormatter()
            formatter.unitsStyle = style
            formatter.zeroFormattingBehavior = padding
            formatter.allowedUnits = duration >= 3600 ? [.hour, .minute, .second] : [.minute, .second]
            return formatter.string(from: max(duration.rounded(), 1)) ?? ""
        }
    }
}
