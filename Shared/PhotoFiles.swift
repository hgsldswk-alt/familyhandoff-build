import Foundation
#if canImport(UIKit)
import UIKit
#endif

enum PhotoFiles {
    static let limit = 3

    static var folder: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent(Launch.isUITesting ? "uitest-photos" : "photos", isDirectory: true)
    }

    static func url(_ name: String) -> URL { folder.appendingPathComponent(name) }

    #if canImport(UIKit)
    static func save(_ data: Data) -> String? {
        guard let image = UIImage(data: data) else { return nil }
        let longest = max(image.size.width, image.size.height)
        let scale = min(1, 1600 / max(longest, 1))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        guard let jpeg = resized.jpegData(compressionQuality: 0.8) else { return nil }
        let name = UUID().uuidString + ".jpg"
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        do { try jpeg.write(to: url(name), options: [.atomic, .completeFileProtection]) } catch { return nil }
        return name
    }

    static func image(_ name: String) -> UIImage? { UIImage(contentsOfFile: url(name).path) }
    #endif

    static func delete(_ names: [String]) {
        for name in names { try? FileManager.default.removeItem(at: url(name)) }
    }
}
