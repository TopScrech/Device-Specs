import CoreNFC
import OSLog

@Observable
final class NFCTestVM: NSObject {
    static var isSupported: Bool {
        NFCTagReaderSession.readingAvailable
    }
    
    /// Newest first
    private(set) var tags: [ScannedTag] = []
    private(set) var isScanning = false
    
    var isTimedOut = false
    var isFailed = false
    
    @ObservationIgnored private var session: NFCTagReaderSession?
    
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "NFCTestVM")
    
    func scan() {
        guard !isScanning else {
            return
        }
        
        // The delegate relies on the callbacks being delivered on the main queue
        session = NFCTagReaderSession(
            pollingOption: [.iso14443, .iso15693, .iso18092],
            delegate: self,
            queue: .main
        )
        
        guard let session else {
            isFailed = true
            return
        }
        
        session.alertMessage = String(localized: "Hold a tag or a card near the top of the device")
        session.begin()
        isScanning = true
    }
    
    func stop() {
        session?.invalidate()
    }
}

extension NFCTestVM: @preconcurrency NFCTagReaderSessionDelegate {
    func tagReaderSessionDidBecomeActive(_ session: NFCTagReaderSession) {}
    
    /// Finding a tag is enough to prove that the reader works, so there is no need to connect to it
    func tagReaderSession(_ session: NFCTagReaderSession, didDetect tags: [NFCTag]) {
        self.tags.insert(contentsOf: tags.compactMap(ScannedTag.init), at: 0)
        
        session.alertMessage = String(localized: "Tag detected")
        session.invalidate()
    }
    
    /// Also gets called after a successful scan
    func tagReaderSession(_ session: NFCTagReaderSession, didInvalidateWithError error: any Error) {
        self.session = nil
        isScanning = false
        
        switch (error as? NFCReaderError)?.code {
        case .readerSessionInvalidationErrorUserCanceled:
            break
            
        case .readerSessionInvalidationErrorSessionTimeout:
            isTimedOut = true
            
        default:
            logger.error("NFC session failed: \(error)")
            isFailed = true
        }
    }
}
