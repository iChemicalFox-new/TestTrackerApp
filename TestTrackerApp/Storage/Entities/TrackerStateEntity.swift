import SwiftData
import Foundation

@Model
final class TrackerStateEntity {
    @Attribute(.unique) var trackerId: Int

    var latitude: Double?
    var longitude: Double?
    var speed: Double?
    var heading: Int?
    var lastUpdate: Date?
    var connectionStatus: String?
    var movementStatus: String?

    init(
        trackerId: Int,
        latitude: Double? = nil,
        longitude: Double? = nil,
        speed: Double? = nil,
        heading: Int? = nil,
        lastUpdate: Date? = nil,
        connectionStatus: String? = nil,
        movementStatus: String? = nil
    ) {
        self.trackerId = trackerId
        self.latitude = latitude
        self.longitude = longitude
        self.speed = speed
        self.heading = heading
        self.lastUpdate = lastUpdate
        self.connectionStatus = connectionStatus
        self.movementStatus = movementStatus
    }
}
