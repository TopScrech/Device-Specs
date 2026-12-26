/// Moves data in one direction until it's stopped
nonisolated protocol SpeedTestTransferring: AnyObject, Sendable {
    var bytes: Int64 { get }
    
    /// Where the server is, if it's already known
    var location: String? { get }
    
    /// Nothing is transferred anymore
    var hasFailed: Bool { get }
    
    func start()
    
    func stop()
}
