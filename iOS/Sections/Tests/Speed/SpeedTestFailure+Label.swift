import SwiftUI

extension SpeedTestFailure {
    var title: Text {
        switch self {
        case .connection: Text("The speed test failed")
        case .dailyLimit: Text("Daily M-Lab limit reached")
        }
    }
    
    var message: Text {
        switch self {
        case .connection: Text("Check your connection or try again later")
        case .dailyLimit: Text("Try again tomorrow or choose another server")
        }
    }
}
