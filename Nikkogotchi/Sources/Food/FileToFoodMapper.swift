import Foundation
import UniformTypeIdentifiers

/// Maps file metadata to food types for the drag-and-drop feeding system (V1).
enum FileToFoodMapper {
    /// Determine the food type based on a file URL.
    static func foodType(for fileURL: URL) -> FoodType {
        let ext = fileURL.pathExtension.lowercased()

        // Check by extension first for common types
        switch ext {
        // Images
        case "png", "jpg", "jpeg", "gif", "webp", "svg", "bmp", "tiff", "heic":
            return .berry

        // Videos
        case "mp4", "mov", "avi", "mkv", "webm", "m4v":
            return .feast

        // Audio
        case "mp3", "wav", "aac", "flac", "m4a", "ogg":
            return .treat

        // Code
        case "swift", "py", "js", "ts", "rs", "go", "java", "c", "cpp", "h", "rb", "kt",
             "cs", "php", "html", "css", "json", "yaml", "yml", "toml", "xml", "sh", "bash":
            return .brainFood

        // Documents
        case "pdf", "doc", "docx", "txt", "rtf", "md", "pages":
            return .bread

        // Archives
        case "zip", "tar", "gz", "rar", "7z", "dmg", "iso":
            return .mysteryBox

        // Executables
        case "app", "exe", "msi", "pkg":
            return .junkFood

        // Spreadsheets / data
        case "xlsx", "csv", "xls", "numbers":
            return .bread

        default:
            return .snack
        }
    }

    /// Get a size-based multiplier for the food effect.
    static func sizeMultiplier(for fileURL: URL) -> Double {
        let fileSize = (try? FileManager.default.attributesOfItem(atPath: fileURL.path)[.size] as? UInt64) ?? 0

        switch fileSize {
        case 0..<1024:
            return 0.5
        case 1024..<(1024 * 1024):
            return 1.0
        case (1024 * 1024)..<(100 * 1024 * 1024):
            return 1.5
        default:
            return 2.0
        }
    }
}
