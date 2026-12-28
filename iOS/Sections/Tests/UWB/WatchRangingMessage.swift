import Foundation

struct WatchRangingMessage: Codable {
    /// Archived `NIDiscoveryToken` of the sender, missing once the test is closed
    var token: Data?
    
    /// Replies aren't answered, so that the devices don't keep sending tokens to each other
    var isReply = false
}
