extension SpeedTestProvider {
    /// M-Lab needs WebSockets, which watchOS only allows for calls and audio streaming
    static let available: [Self] = [.cloudflare, .apple]
}
