import Foundation

@Observable
@MainActor
public final class OperationDestinationStore {
    private let url: URL
    public private(set) var destinations: [OperationDestination] = []

    public init(filename: String = "destinations.json") {
        self.url = SharedContainer.storageURL(filename: filename)
    }

    public func allDestinations() -> [OperationDestination] {
        destinations
    }

    public func load() {
        do {
            let data = try Data(contentsOf: url)
            destinations = try JSONDecoder().decode([OperationDestination].self, from: data)
        } catch {
            destinations = []
        }
    }

    public func upsert(_ destination: OperationDestination) {
        var updated = destinations
        if let index = updated.firstIndex(where: { $0.id == destination.id }) {
            updated[index] = destination
        } else {
            updated.append(destination)
        }
        destinations = updated
        save(destinations: updated)
    }

    public func delete(_ destination: OperationDestination) {
        let updated = destinations.filter { $0.id != destination.id }
        destinations = updated
        save(destinations: updated)
    }

    private func save(destinations: [OperationDestination]) {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .withoutEscapingSlashes]
            let data = try encoder.encode(destinations)
            try data.write(to: url, options: .atomic)
        } catch {
            print("Failed to save destinations: \(error)")
        }
    }
}

