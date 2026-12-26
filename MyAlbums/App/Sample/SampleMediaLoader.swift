//
//  SampleMediaLoader.swift
//  MyAlbums
//

#if DEBUG
import Combine
import UIKit

/// Draws landscapes instead of loading photos.
@MainActor
final class SampleMediaLoader: MediaLoading {
    private let cache = NSCache<NSString, UIImage>()

    func loadThumbnail(for item: MediaItem,
                       pixels: CGFloat,
                       completion: @escaping @MainActor (UIImage?) -> Void) -> AnyCancellable {
        let key = "\(item.id)-\(Int(pixels))" as NSString
        if let image = cache.object(forKey: key) {
            completion(image)
            return AnyCancellable {}
        }
        let task = Task { [cache] in
            let image = await SampleLandscape.draw(seed: item.id, size: CGSize(width: pixels, height: pixels))
            cache.setObject(image, forKey: key)
            if !Task.isCancelled { completion(image) }
        }
        return AnyCancellable { task.cancel() }
    }

    func startPreparingThumbnails(for items: [MediaItem], pixels: CGFloat) {}
    func stopPreparingThumbnails(for items: [MediaItem], pixels: CGFloat) {}
    func prepareContent(for item: MediaItem) {}

    func content(for item: MediaItem) -> AsyncThrowingStream<MediaContentEvent, Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                let image = await SampleLandscape.draw(seed: item.id, size: CGSize(width: 1200, height: 1500))
                continuation.yield(.content(.image(image)))
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    func exportFile(for item: MediaItem) async throws -> URL {
        let image = await SampleLandscape.draw(seed: item.id, size: CGSize(width: 1200, height: 1500))
        let fileURL = try TemporaryFiles.makeURL(fileName: (item.title ?? "Photo") + ".jpg")
        try image.jpegData(compressionQuality: 0.9)?.write(to: fileURL)
        return fileURL
    }
}

/// A sky, a sun and a few hills. The same seed always gives the same picture.
enum SampleLandscape {
    private struct Palette {
        let top: UIColor
        let bottom: UIColor
        let hill: UIColor
    }

    private static let palettes = [
        Palette(top: UIColor(hue: 0.58, saturation: 0.65, brightness: 0.85, alpha: 1),
                bottom: UIColor(hue: 0.12, saturation: 0.25, brightness: 1, alpha: 1),
                hill: UIColor(hue: 0.38, saturation: 0.55, brightness: 0.55, alpha: 1)),
        Palette(top: UIColor(hue: 0.75, saturation: 0.55, brightness: 0.5, alpha: 1),
                bottom: UIColor(hue: 0.05, saturation: 0.6, brightness: 1, alpha: 1),
                hill: UIColor(hue: 0.72, saturation: 0.5, brightness: 0.4, alpha: 1)),
        Palette(top: UIColor(hue: 0.52, saturation: 0.5, brightness: 0.9, alpha: 1),
                bottom: UIColor(hue: 0.5, saturation: 0.1, brightness: 1, alpha: 1),
                hill: UIColor(hue: 0.54, saturation: 0.65, brightness: 0.6, alpha: 1)),
        Palette(top: UIColor(hue: 0.95, saturation: 0.45, brightness: 0.85, alpha: 1),
                bottom: UIColor(hue: 0.13, saturation: 0.5, brightness: 1, alpha: 1),
                hill: UIColor(hue: 0.98, saturation: 0.5, brightness: 0.45, alpha: 1))
    ]

    nonisolated static func draw(seed: String, size: CGSize) async -> UIImage {
        let number = Int(seed) ?? 0
        /// A repeatable value from 0 to 1.
        func value(_ salt: Int) -> CGFloat { CGFloat((number * 7919 + salt * 104_729) % 997) / 997 }

        let palette = palettes[number % palettes.count]
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { renderer in
            let context = renderer.cgContext
            let colors = [palette.top.cgColor, palette.bottom.cgColor] as CFArray
            if let sky = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: nil) {
                context.drawLinearGradient(sky, start: .zero, end: CGPoint(x: 0, y: size.height * 0.8),
                                           options: .drawsAfterEndLocation)
            }
            let radius = size.width * (0.07 + 0.05 * value(1))
            let sun = CGPoint(x: size.width * (0.15 + 0.7 * value(2)), y: size.height * (0.15 + 0.25 * value(3)))
            UIColor.white.withAlphaComponent(0.85).setFill()
            context.fillEllipse(in: CGRect(x: sun.x - radius, y: sun.y - radius, width: radius * 2, height: radius * 2))

            for layer in 0..<3 {
                let base = size.height * (0.5 + 0.16 * CGFloat(layer))
                let height = size.height * (0.09 + 0.08 * value(10 + layer))
                let phase = value(20 + layer) * 2 * .pi
                let waves = 1 + 1.5 * value(30 + layer)
                let path = UIBezierPath()
                path.move(to: CGPoint(x: 0, y: size.height))
                for step in 0...40 {
                    let fraction = CGFloat(step) / 40
                    let wave = sin(fraction * waves * 2 * .pi + phase)
                    path.addLine(to: CGPoint(x: size.width * fraction, y: base - height * wave))
                }
                path.addLine(to: CGPoint(x: size.width, y: size.height))
                path.close()
                palette.hill.withAlphaComponent(0.45 + 0.25 * CGFloat(layer)).setFill()
                path.fill()
            }
        }
    }
}
#endif
