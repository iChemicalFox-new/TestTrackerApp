import SwiftData
import Foundation

@MainActor
final class TrackerSyncService {
    private let api: APIManager
    private let modelContext: ModelContext

    convenience init(modelContext: ModelContext) {
        self.init(api: APIManager(), modelContext: modelContext)
    }

    init(api: APIManager, modelContext: ModelContext) {
        self.api = api
        self.modelContext = modelContext
    }

    func refreshTrackers() async throws {
        let trackers = try await api.getTrackers()

        for dto in trackers {
            let trackerId = dto.id

            let descriptor = FetchDescriptor<TrackerEntity>(
                predicate: #Predicate { tracker in
                    tracker.id == trackerId
                }
            )

            let existing = try modelContext.fetch(descriptor).first

            if let existing {
                existing.label = dto.label
                existing.groupId = dto.groupId
                existing.isClone = dto.clone
                existing.sourceId = dto.source?.id
                existing.deviceId = dto.source?.deviceId
                existing.model = dto.source?.model
                existing.isBlocked = dto.source?.blocked
            } else {
                let entity = TrackerEntity(
                    id: dto.id,
                    label: dto.label,
                    groupId: dto.groupId,
                    isClone: dto.clone,
                    sourceId: dto.source?.id,
                    deviceId: dto.source?.deviceId,
                    model: dto.source?.model,
                    isBlocked: dto.source?.blocked
                )

                modelContext.insert(entity)
            }
        }

        try modelContext.save()
    }

    func refreshStates(for trackerIds: [Int]) async throws {
        guard !trackerIds.isEmpty else { return }

        let response = try await api.getStates(for: trackerIds)

        for (trackerIdString, stateDTO) in response.states {
            guard let trackerId = Int(trackerIdString) else {
                continue
            }

            let trackerDescriptor = FetchDescriptor<TrackerEntity>(
                predicate: #Predicate { tracker in
                    tracker.id == trackerId
                }
            )

            guard let tracker = try modelContext.fetch(trackerDescriptor).first else {
                continue
            }

            let stateDescriptor = FetchDescriptor<TrackerStateEntity>(
                predicate: #Predicate { state in
                    state.trackerId == trackerId
                }
            )

            let existingState = try modelContext.fetch(stateDescriptor).first

            let latitude = stateDTO.gps?.location?.lat
            let longitude = stateDTO.gps?.location?.lng

            if let existingState {
                existingState.latitude = latitude
                existingState.longitude = longitude
                existingState.speed = stateDTO.gps?.speed
                existingState.heading = stateDTO.gps?.heading
                existingState.connectionStatus = stateDTO.connectionStatus
                existingState.movementStatus = stateDTO.movementStatus

                tracker.state = existingState
            } else {
                let newState = TrackerStateEntity(
                    trackerId: trackerId,
                    latitude: latitude,
                    longitude: longitude,
                    speed: stateDTO.gps?.speed,
                    heading: stateDTO.gps?.heading,
                    lastUpdate: nil,
                    connectionStatus: stateDTO.connectionStatus,
                    movementStatus: stateDTO.movementStatus
                )

                tracker.state = newState
                modelContext.insert(newState)
            }
        }

        try modelContext.save()
    }
}
