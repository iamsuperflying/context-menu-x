import Cocoa
import FinderSync

final class FinderExtension: FIFinderSync {
    override init() {
        super.init()
        Task { @MainActor in
            StoreManager.shared.loadAllStores()
        }
    }

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        switch menuKind {
        case .contextualMenuForContainer, .contextualMenuForItems, .contextualMenuForSidebar:
            return buildContextMenu()
        default:
            return nil
        }
    }

    private func buildContextMenu() -> NSMenu? {
        let menu = NSMenu(title: "ContextMenuX")
        addNewFileSection(to: menu)
        addOperationsSection(to: menu)
        addFavoritesSection(to: menu)
        return menu.items.isEmpty ? nil : menu
    }

    private func addNewFileSection(to menu: NSMenu) {
        let templates = TemplateStore.loadSnapshot()
        guard !templates.isEmpty else { return }

        let parentItem = NSMenuItem(title: "新建文件", action: nil, keyEquivalent: "")
        let submenu = NSMenu(title: "新建文件")

        for template in templates {
            let item = NSMenuItem(title: template.displayName, action: #selector(createFileFromTemplate(_:)), keyEquivalent: "")
            item.representedObject = template
            item.target = self
            submenu.addItem(item)
        }

        parentItem.submenu = submenu
        menu.addItem(parentItem)
    }

    private func addOperationsSection(to menu: NSMenu) {
        let unsafeSelf = UnsafeSendable(self)
        let unsafeMenu = UnsafeSendable(menu)
        Task {
            await MainActor.run {
                let destinations = StoreManager.shared.operationStore.destinations
                guard !destinations.isEmpty else { return }

                unsafeMenu.value.addItem(.separator())
                for destination in destinations {
                    let title = destination.kind == .move ? "移动到：\(destination.name)" : "复制到：\(destination.name)"
                    let item = NSMenuItem(title: title, action: #selector(unsafeSelf.value.handleDestination(_:)), keyEquivalent: "")
                    item.representedObject = destination
                    item.target = unsafeSelf.value
                    unsafeMenu.value.addItem(item)
                }
            }
        }
    }

    private func addFavoritesSection(to menu: NSMenu) {
        let unsafeSelf = UnsafeSendable(self)
        let unsafeMenu = UnsafeSendable(menu)
        Task {
            await MainActor.run {
                let bookmarks = StoreManager.shared.bookmarkStore.bookmarks
                guard !bookmarks.isEmpty else { return }

                unsafeMenu.value.addItem(.separator())
                let parentItem = NSMenuItem(title: "常用目录", action: nil, keyEquivalent: "")
                let submenu = NSMenu(title: "常用目录")

                for bookmark in bookmarks {
                    let item = NSMenuItem(title: bookmark.name, action: #selector(unsafeSelf.value.openBookmark(_:)), keyEquivalent: "")
                    item.representedObject = bookmark
                    item.target = unsafeSelf.value
                    submenu.addItem(item)
                }

                parentItem.submenu = submenu
                unsafeMenu.value.addItem(parentItem)
            }
        }
    }

    @objc private func createFileFromTemplate(_ sender: NSMenuItem) {
        guard let template = sender.representedObject as? FileTemplate else { return }
        // TODO: implement file creation workflow
        NSLog("Create file for template: \(template.displayName)")
    }

    @objc private func handleDestination(_ sender: NSMenuItem) {
        guard let destination = sender.representedObject as? OperationDestination else { return }
        // TODO: implement copy/move workflow
        NSLog("Handle destination: \(destination.name)")
    }

    @objc private func openBookmark(_ sender: NSMenuItem) {
        guard let bookmark = sender.representedObject as? DirectoryBookmark else { return }
        Task {
            let service = BookmarkService()
            do {
                let url = try await service.resolveURL(from: bookmark)
                await MainActor.run {
                    NSWorkspace.shared.open(url)
                }
            } catch {
                NSLog("Failed to open bookmark: \(error.localizedDescription)")
            }
        }
    }
}

