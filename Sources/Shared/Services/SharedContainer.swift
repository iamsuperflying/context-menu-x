import Foundation

enum SharedContainer {
    static let appGroupIdentifier = "group.com.example.ContextMenuX"

    private static let storageDirectoryName = "Data"
    private static let templatesDirectoryName = "Templates"

    static func containerURL() -> URL {
        guard let url = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupIdentifier) else {
            fatalError("Missing app group container")
        }
        return url
    }

    static func storageDirectory() -> URL {
        containerURL().appendingPathComponent(storageDirectoryName, isDirectory: true)
    }

    static func templatesDirectory() -> URL {
        storageDirectory().appendingPathComponent(templatesDirectoryName, isDirectory: true)
    }

    static func storageURL(filename: String) -> URL {
        storageDirectory().appendingPathComponent(filename, isDirectory: false)
    }

    static func templateURL(relativePath: String) -> URL {
        templatesDirectory().appendingPathComponent(relativePath, isDirectory: false)
    }

    static func ensureScaffolding() {
        let fileManager = FileManager.default
        let directories = [storageDirectory(), templatesDirectory()]
        for directory in directories {
            if !fileManager.fileExists(atPath: directory.path) {
                do {
                    try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
                } catch {
                    fatalError("Unable to create shared container directory: \(directory.path), error: \(error)")
                }
            }
        }
    }
}

