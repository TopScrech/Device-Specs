import SwiftUI

extension View {
    /// Lists on tvOS scroll only by moving the focus, so rows without an action have to take it too
    /// Apply it to every row, not to a group of them
    func focusableRow() -> some View {
#if os(tvOS)
        modifier(FocusableRow())
#else
        self
#endif
    }
}
