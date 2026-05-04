import Foundation
import SwiftData
import Observation

struct TrackerItem: Equatable, Identifiable {
    let id: Int
    let label: String
    let groupId: Int?
    let isClone: Bool

    let latitude: Double?
    let longitude: Double?
    let speed: Double?
    let heading: Int?

    let connectionStatus: String?
    let movementStatus: String?
}

@Observable
@MainActor
final class TrackerListViewModel {
    private let sync: TrackerSyncService
    private let modelContext: ModelContext

    var items: [TrackerItem] = []
    var isLoading = false
    var errorMessage: String?

    convenience init(modelContext: ModelContext) {
        self.init(modelContext: modelContext, sync: TrackerSyncService(modelContext: modelContext))
    }

    init(modelContext: ModelContext, sync: TrackerSyncService) {
        self.modelContext = modelContext
        self.sync = sync
    }

    func load() async {
        errorMessage = nil

        do {
            items = try fetchItemsFromStorage()
        } catch {
            errorMessage = error.localizedDescription
        }

        await refresh()
    }

    func refresh() async {
        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            try await sync.refreshTrackers()

            let ids = try fetchAllTrackerIds()

            if !ids.isEmpty {
                try await sync.refreshStates(for: ids)
            }

            items = try fetchItemsFromStorage()
        } catch {
            errorMessage = makeUserFriendlyMessage(from: error)
        }
    }

    private func fetchItemsFromStorage() throws -> [TrackerItem] {
        let descriptor = FetchDescriptor<TrackerEntity>(
            sortBy: [
                SortDescriptor(\.label, order: .forward)
            ]
        )

        let trackers = try modelContext.fetch(descriptor)

        return trackers.map { tracker in
            let state = tracker.state

            return TrackerItem(
                id: tracker.id,
                label: tracker.label,
                groupId: tracker.groupId,
                isClone: tracker.isClone,
                latitude: state?.latitude,
                longitude: state?.longitude,
                speed: state?.speed,
                heading: state?.heading,
                connectionStatus: state?.connectionStatus,
                movementStatus: state?.movementStatus
            )
        }
    }

    private func fetchAllTrackerIds() throws -> [Int] {
        let descriptor = FetchDescriptor<TrackerEntity>()
        let trackers = try modelContext.fetch(descriptor)

        return trackers.map { $0.id }
    }

    private func makeUserFriendlyMessage(from error: Error) -> String {
        switch error {
        case APIError.sessionExpired:
            return "Session expired. Please log in again."

        case APIError.notAuthorized:
            return "User is not authorized. Please log in again."

        case APIError.backend(_, let description):
            return description

        case NetworkError.invalidResponse:
            return "Invalid server response. Please try again."

        case NetworkError.httpStatus:
            return "Server error. Please try again later."

        default:
            let nsError = error as NSError

            if nsError.domain == NSURLErrorDomain {
                switch nsError.code {
                case NSURLErrorNotConnectedToInternet:
                    return "No internet connection. Showing cached data if available."
                case NSURLErrorTimedOut:
                    return "Request timed out. Please try again."
                default:
                    return "Network error. Please try again later."
                }
            }

            return error.localizedDescription
        }
    }
}
