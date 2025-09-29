import Foundation
import os.log

@Observable
@MainActor
public final class TemplateStore {
    private let url: URL
    private let log = Logger(subsystem: "com.roc.ContextMenuX", category: "TemplateStore")
    public private(set) var templates: [FileTemplate] = []

    public init(filename: String = "templates.json") {
        self.url = SharedContainer.storageURL(filename: filename)
    }

    public func loadDefaultsIfNeeded() {
        SharedContainer.ensureScaffolding()
        let fileManager = FileManager.default
        if !fileManager.fileExists(atPath: url.path) {
            save(templates: Self.defaultTemplates)
        }
        templates = Self.loadSnapshot(url: url) ?? Self.defaultTemplates
    }

    public func allTemplates() -> [FileTemplate] {
        templates
    }

    public func upsert(_ template: FileTemplate) {
        var updated = templates
        if let index = updated.firstIndex(where: { $0.id == template.id }) {
            updated[index] = template
        } else {
            updated.append(template)
        }
        templates = updated
        save(templates: updated)
    }

    public func delete(_ template: FileTemplate) {
        let updated = templates.filter { $0.id != template.id }
        templates = updated
        save(templates: updated)
    }

    private func save(templates: [FileTemplate]) {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .withoutEscapingSlashes]
            let data = try encoder.encode(templates)
            try data.write(to: url, options: .atomic)
        } catch {
            log.error("Failed to save templates: \(error.localizedDescription)")
        }
    }

    public nonisolated static func loadSnapshot() -> [FileTemplate] {
        let url = SharedContainer.storageURL(filename: "templates.json")
        return loadSnapshot(url: url) ?? defaultTemplates
    }

    private nonisolated static func loadSnapshot(url: URL) -> [FileTemplate]? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        let decoder = JSONDecoder()
        return try? decoder.decode([FileTemplate].self, from: data)
    }

    private nonisolated static let defaultTemplates: [FileTemplate] = [
        .init(
            displayName: "Plain Text",
            fileExtension: "txt",
            uniformTypeIdentifier: "public.plain-text",
            isDefault: true,
            source: .bundle(.init(resourceName: "DefaultText", fileExtension: "txt")),
            contentStrategy: .copy
        ),
        .init(
            displayName: "Rich Text",
            fileExtension: "rtf",
            uniformTypeIdentifier: "public.rtf",
            isDefault: true,
            source: .bundle(.init(resourceName: "DefaultRTF", fileExtension: "rtf")),
            contentStrategy: .copy
        ),
        .init(
            displayName: "Markdown",
            fileExtension: "md",
            uniformTypeIdentifier: "net.daringfireball.markdown",
            isDefault: true,
            source: .bundle(.init(resourceName: "DefaultMarkdown", fileExtension: "md")),
            contentStrategy: .copy
        ),
        .init(
            displayName: "XML",
            fileExtension: "xml",
            uniformTypeIdentifier: "public.xml",
            isDefault: true,
            source: .bundle(.init(resourceName: "DefaultXML", fileExtension: "xml")),
            contentStrategy: .copy
        ),
        .init(
            displayName: "Word",
            fileExtension: "docx",
            uniformTypeIdentifier: "org.openxmlformats.wordprocessingml.document",
            isDefault: true,
            contentStrategy: .createEmpty
        ),
        .init(
            displayName: "Excel",
            fileExtension: "xlsx",
            uniformTypeIdentifier: "org.openxmlformats.spreadsheetml.sheet",
            isDefault: true,
            contentStrategy: .createEmpty
        ),
        .init(
            displayName: "PowerPoint",
            fileExtension: "pptx",
            uniformTypeIdentifier: "org.openxmlformats.presentationml.presentation",
            isDefault: true,
            contentStrategy: .createEmpty
        ),
        .init(
            displayName: "WPS Writer",
            fileExtension: "wps",
            uniformTypeIdentifier: "com.wps.writer",
            isDefault: true,
            contentStrategy: .createEmpty
        ),
        .init(
            displayName: "WPS Spreadsheet",
            fileExtension: "et",
            uniformTypeIdentifier: "com.wps.spreadsheet",
            isDefault: true,
            contentStrategy: .createEmpty
        ),
        .init(
            displayName: "WPS Presentation",
            fileExtension: "dps",
            uniformTypeIdentifier: "com.wps.presentation",
            isDefault: true,
            contentStrategy: .createEmpty
        ),
        .init(
            displayName: "Pages",
            fileExtension: "pages",
            uniformTypeIdentifier: "com.apple.iwork.pages.sffpages",
            isDefault: true,
            contentStrategy: .createEmpty
        ),
        .init(
            displayName: "Numbers",
            fileExtension: "numbers",
            uniformTypeIdentifier: "com.apple.iwork.numbers.sffnumbers",
            isDefault: true,
            contentStrategy: .createEmpty
        ),
        .init(
            displayName: "Keynote",
            fileExtension: "key",
            uniformTypeIdentifier: "com.apple.iwork.keynote.sffkey",
            isDefault: true,
            contentStrategy: .createEmpty
        ),
        .init(
            displayName: "Adobe Illustrator",
            fileExtension: "ai",
            uniformTypeIdentifier: "com.adobe.illustrator.ai",
            isDefault: true,
            contentStrategy: .createEmpty
        ),
        .init(
            displayName: "Photoshop",
            fileExtension: "psd",
            uniformTypeIdentifier: "com.adobe.photoshop-image",
            isDefault: true,
            contentStrategy: .createEmpty
        )
    ]
}

