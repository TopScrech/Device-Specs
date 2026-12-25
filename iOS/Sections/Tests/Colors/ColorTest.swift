import SwiftUI

struct ColorTest: Identifiable {
    let id = UUID()
    let name: LocalizedStringKey
    let color: Color
    
    init(_ name: LocalizedStringKey, color: Color) {
        self.name = name
        self.color = color
    }
    
    static let all: [ColorTest] = [
        .init("White", color: .white),
        .init("Black", color: .black),
        .init("Red", color: .red),
        .init("Green", color: .green),
        .init("Blue", color: .blue)
    ]
}
