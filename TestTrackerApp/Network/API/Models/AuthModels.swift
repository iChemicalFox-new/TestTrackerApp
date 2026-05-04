struct AuthRequest: Encodable {
    let login: String
    let password: String
}

struct AuthResponse: Decodable {
    let success: Bool
    let hash: String
}
