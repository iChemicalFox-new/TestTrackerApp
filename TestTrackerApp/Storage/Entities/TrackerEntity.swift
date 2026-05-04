import SwiftData
import Foundation

@Model
final class TrackerEntity {
    @Attribute(.unique) var id: Int
    var label: String
    var groupId: Int?
    var isClone: Bool
    var sourceId: Int?
    var deviceId: String?
    var model: String?
    var isBlocked: Bool?

    var state: TrackerStateEntity?

    init(
        id: Int,
        label: String,
        groupId: Int?,
        isClone: Bool,
        sourceId: Int? = nil,
        deviceId: String? = nil,
        model: String? = nil,
        isBlocked: Bool? = nil
    ) {
        self.id = id
        self.label = label
        self.groupId = groupId
        self.isClone = isClone
        self.sourceId = sourceId
        self.deviceId = deviceId
        self.model = model
        self.isBlocked = isBlocked
    }
}
