import SwiftUI

/// Stands in for a screen that doesn't exist yet.
public struct PlaceholderView: View {
    private let title: String

    public init(title: String) {
        self.title = title
    }

    public var body: some View {
        Text(title)
            .font(.largeTitle)
    }
}
