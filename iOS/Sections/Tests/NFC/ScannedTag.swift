import CoreNFC

struct ScannedTag: Identifiable {
    let id = UUID()
    let type: String
    let identifier: String
    
    init(type: String, identifier: Data) {
        self.type = type
        self.identifier = identifier
            .map { String(format: "%02X", $0) }
            .joined(separator: ":")
    }
    
    init?(_ tag: NFCTag) {
        switch tag {
        case .miFare(let tag):
            self.init(type: Self.name(of: tag.mifareFamily), identifier: tag.identifier)
            
        case .iso7816(let tag):
            self.init(type: "ISO 7816", identifier: tag.identifier)
            
        case .iso15693(let tag):
            self.init(type: "ISO 15693", identifier: tag.identifier)
            
        case .feliCa(let tag):
            self.init(type: "FeliCa", identifier: tag.currentIDm)
            
        @unknown default:
            return nil
        }
    }
    
    private static func name(of family: NFCMiFareFamily) -> String {
        switch family {
        case .ultralight: "MIFARE Ultralight"
        case .plus: "MIFARE Plus"
        case .desfire: "MIFARE DESFire"
        // Reported for any other compatible tag, not only the MIFARE ones
        default: "ISO 14443 Type A"
        }
    }
}
