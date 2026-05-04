import Foundation
import SwiftData
import Observation

@Observable
@MainActor
final class TrackerDetailViewModel {
    private let trackerId: Int
    private let modelContext: ModelContext
    private let sync: TrackerSyncService

    var item: TrackerDetailItem?
    var errorMessage: String?

    init(trackerId: Int, modelContext: ModelContext) {
        self.trackerId = trackerId
        self.modelContext = modelContext
        self.sync = TrackerSyncService(modelContext: modelContext)
    }

    func load() {
        do {
            item = try fetchItemFromStorage()
            errorMessage = nil
        } catch {
            item = nil
            errorMessage = error.localizedDescription
        }
    }

    func pollSelectedTrackerState() async {
        while !Task.isCancelled {
            do {
                try await sync.refreshStates(for: [trackerId])
                item = try fetchItemFromStorage()
                errorMessage = nil
            } catch {
                errorMessage = error.localizedDescription
            }

            do {
                try await Task.sleep(for: .seconds(10))
            } catch {
                return
            }
        }
    }

    private func fetchItemFromStorage() throws -> TrackerDetailItem? {
        let id = trackerId

        let descriptor = FetchDescriptor<TrackerEntity>(
            predicate: #Predicate { tracker in
                tracker.id == id
            }
        )

        guard let tracker = try modelContext.fetch(descriptor).first else {
            return nil
        }

        let state = tracker.state

        return TrackerDetailItem(
            id: tracker.id,
            label: tracker.label,
            model: tracker.model,
            deviceId: tracker.deviceId,
            latitude: state?.latitude,
            longitude: state?.longitude,
            speed: state?.speed,
            heading: state?.heading,
            connectionStatus: state?.connectionStatus,
            movementStatus: state?.movementStatus
        )
    }
}

// MARK: TrackerDetailItem

struct TrackerDetailItem: Equatable {
    let id: Int
    let label: String
    let model: String?
    let deviceId: String?

    let latitude: Double?
    let longitude: Double?
    let speed: Double?
    let heading: Int?

    let connectionStatus: String?
    let movementStatus: String?
}
