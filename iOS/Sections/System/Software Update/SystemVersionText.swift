import ScrechKit

/// Shows the installed system and, when there is one, the available update: "iOS 26 -> 26.1"
struct SystemVersionText: View {
    private let system: String
    private let update: String?
    
    init(_ system: String, update: String?) {
        self.system = system
        self.update = update
    }
    
    private var text: Text {
        guard let update else {
            return Text(verbatim: system)
        }
        
        let highlight = Text(verbatim: "-> \(update)")
            .foregroundStyle(.yellow)
        
        return Text("\(Text(verbatim: system)) \(highlight)")
    }
    
    var body: some View {
        text
            .contentTransition(.numericText())
            .animation(.default, value: update)
    }
}

#Preview {
    VStack(alignment: .leading) {
        SystemVersionText("iOS 26", update: nil)
        SystemVersionText("iOS 26", update: "26.1")
        SystemVersionText("iOS 26", update: "26.1 beta 2")
    }
    .darkSchemePreferred()
}
