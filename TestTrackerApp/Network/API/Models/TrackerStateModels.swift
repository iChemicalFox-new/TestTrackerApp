struct TrackerStatesResponse: Decodable {
    let success: Bool
    let states: [String: TrackerStateDTO]
}

struct TrackerStatesRequest: Encodable {
    let hash: String
    let trackers: [Int]
    let allowNotExist: Bool
    let listBlocked: Bool
}

struct TrackerStateDTO: Decodable {
    let sourceId: Int?
    let gps: GPSStateDTO?
    let connectionStatus: String?
    let movementStatus: String?
    let lastUpdate: String?
}

struct GPSStateDTO: Decodable {
    let updated: String?
    let signalLevel: Int?
    let location: LocationDTO?
    let heading: Int?
    let speed: Double?
    let alt: Double?
}

struct LocationDTO: Decodable {
    let lat: Double
    let lng: Double
}
