/// Cloudflare names its data centers after the nearest airport
nonisolated enum SpeedTestLocation {
    /// Returns only the code for the less common locations
    static func name(of code: String) -> String {
        cities[code].map { "\($0) (\(code))" } ?? code
    }
    
    private static let cities = [
        "ADL": "Adelaide", "AKL": "Auckland", "ALA": "Almaty", "AMM": "Amman", "AMS": "Amsterdam",
        "ARN": "Stockholm", "ATH": "Athens", "ATL": "Atlanta", "BCN": "Barcelona", "BEG": "Belgrade",
        "BKK": "Bangkok", "BLR": "Bengaluru", "BNE": "Brisbane", "BOG": "Bogotá", "BOM": "Mumbai",
        "BOS": "Boston", "BRU": "Brussels", "BTS": "Bratislava", "BUD": "Budapest", "CAI": "Cairo",
        "CDG": "Paris", "CGK": "Jakarta", "CPH": "Copenhagen", "CPT": "Cape Town", "DEL": "New Delhi",
        "DEN": "Denver", "DFW": "Dallas", "DME": "Moscow", "DOH": "Doha", "DTW": "Detroit",
        "DUB": "Dublin", "DUS": "Düsseldorf", "DXB": "Dubai", "EWR": "Newark", "EZE": "Buenos Aires",
        "FCO": "Rome", "FRA": "Frankfurt", "GIG": "Rio de Janeiro", "GRU": "São Paulo", "GVA": "Geneva",
        "HAM": "Hamburg", "HAN": "Hanoi", "HEL": "Helsinki", "HKG": "Hong Kong", "IAD": "Ashburn",
        "IAH": "Houston", "ICN": "Seoul", "IST": "Istanbul", "JNB": "Johannesburg", "KBP": "Kyiv",
        "KIX": "Osaka", "KUL": "Kuala Lumpur", "LAX": "Los Angeles", "LED": "Saint Petersburg", "LHR": "London",
        "LIM": "Lima", "LIS": "Lisbon", "LOS": "Lagos", "LUX": "Luxembourg", "MAA": "Chennai",
        "MAD": "Madrid", "MAN": "Manchester", "MEL": "Melbourne", "MEX": "Mexico City", "MIA": "Miami",
        "MNL": "Manila", "MRS": "Marseille", "MSP": "Minneapolis", "MUC": "Munich", "MXP": "Milan",
        "NBO": "Nairobi", "NRT": "Tokyo", "ORD": "Chicago", "OSL": "Oslo", "OTP": "Bucharest",
        "PDX": "Portland", "PER": "Perth", "PHL": "Philadelphia", "PHX": "Phoenix", "PRG": "Prague",
        "RIX": "Riga", "RUH": "Riyadh", "SCL": "Santiago", "SEA": "Seattle", "SGN": "Ho Chi Minh City",
        "SIN": "Singapore", "SJC": "San Jose", "SOF": "Sofia", "SYD": "Sydney", "TLL": "Tallinn",
        "TLV": "Tel Aviv", "TPE": "Taipei", "TXL": "Berlin", "VIE": "Vienna", "VNO": "Vilnius",
        "WAW": "Warsaw", "YUL": "Montréal", "YVR": "Vancouver", "YYZ": "Toronto", "ZAG": "Zagreb",
        "ZRH": "Zurich"
    ]
}
