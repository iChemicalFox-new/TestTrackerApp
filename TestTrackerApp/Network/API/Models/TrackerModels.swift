struct TrackerListResponse: Decodable {
    let success: Bool
    let list: [TrackerDTO]
}

struct TrackerListRequest: Encodable {
    let hash: String
}

struct TrackerDTO: Decodable, Identifiable {
    let id: Int
    let label: String
    let clone: Bool
    let groupId: Int?
    let source: TrackerSourceDTO?
}

struct TrackerSourceDTO: Decodable {
    let id: Int
    let deviceId: String?
    let model: String?
    let blocked: Bool?
    let phone: String?
}
