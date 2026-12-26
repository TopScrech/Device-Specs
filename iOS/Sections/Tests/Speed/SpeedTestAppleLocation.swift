/// Apple names its servers after the UN/LOCODE of their city, such as "nlams2-edge-fx-012.ts.apple.com"
nonisolated enum SpeedTestAppleLocation {
    /// Returns only the code for the less common locations
    /// - Parameter via: Value of the "Via" header, the server closest to the device is the last one
    static func name(from via: String) -> String? {
        let server = via
            .split { $0 == " " || $0 == "," }
            .last { $0.hasSuffix(".apple.com") && $0.contains("-edge-") }
        
        guard let server else {
            return nil
        }
        
        let code = server.prefix(5).uppercased()
        
        return cities[code].map { "\($0) (\(code.suffix(3)))" } ?? code
    }
    
    private static let cities = [
        "AEDXB": "Dubai", "ARBUE": "Buenos Aires", "ATVIE": "Vienna", "AUBNE": "Brisbane", "AUMEL": "Melbourne",
        "AUPER": "Perth", "AUSYD": "Sydney", "BEBRU": "Brussels", "BGSOF": "Sofia", "BRRIO": "Rio de Janeiro",
        "BRSAO": "São Paulo", "CAMTR": "Montréal", "CATOR": "Toronto", "CAVAN": "Vancouver", "CHZRH": "Zurich",
        "CLSCL": "Santiago", "COBOG": "Bogotá", "CZPRG": "Prague", "DEBER": "Berlin", "DEDUS": "Düsseldorf",
        "DEFRA": "Frankfurt", "DEHAM": "Hamburg", "DEMUC": "Munich", "DKCPH": "Copenhagen", "ESBCN": "Barcelona",
        "ESMAD": "Madrid", "FIHEL": "Helsinki", "FRMRS": "Marseille", "FRPAR": "Paris", "GBLON": "London",
        "GBMNC": "Manchester", "GRATH": "Athens", "HKHKG": "Hong Kong", "HUBUD": "Budapest", "IDJKT": "Jakarta",
        "IEDUB": "Dublin", "ILTLV": "Tel Aviv", "INBLR": "Bengaluru", "INBOM": "Mumbai", "INDEL": "New Delhi",
        "INMAA": "Chennai", "ITMIL": "Milan", "ITROM": "Rome", "JPOSA": "Osaka", "JPTYO": "Tokyo",
        "KENBO": "Nairobi", "KRSEL": "Seoul", "MXMEX": "Mexico City", "MYKUL": "Kuala Lumpur", "NGLOS": "Lagos",
        "NLAMS": "Amsterdam", "NOOSL": "Oslo", "NZAKL": "Auckland", "PELIM": "Lima", "PHMNL": "Manila",
        "PLWAW": "Warsaw", "PTLIS": "Lisbon", "ROBUH": "Bucharest", "SARUH": "Riyadh", "SESTO": "Stockholm",
        "SGSIN": "Singapore", "THBKK": "Bangkok", "TRIST": "Istanbul", "TWTPE": "Taipei", "USATL": "Atlanta",
        "USBOS": "Boston", "USCHI": "Chicago", "USDAL": "Dallas", "USDEN": "Denver", "USHOU": "Houston",
        "USLAX": "Los Angeles", "USMIA": "Miami", "USNYC": "New York", "USPHX": "Phoenix", "USQAS": "Ashburn",
        "USSEA": "Seattle", "USSJC": "San Jose", "VNSGN": "Ho Chi Minh City", "ZACPT": "Cape Town", "ZAJNB": "Johannesburg"
    ]
}
