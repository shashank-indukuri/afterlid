import AppKit

@MainActor
enum MenuBarIcon {
    // Semibold keeps the small stars crisp; 14 pt is the largest size that fits the menu bar without crowding.
    private static let pointSize: CGFloat = 14
    private static let configuration = NSImage.SymbolConfiguration(pointSize: pointSize, weight: .semibold)

    static func image(_ symbol: String) -> NSImage {
        let base = NSImage(systemSymbolName: symbol, accessibilityDescription: "Afterlid")
        let image = base?.withSymbolConfiguration(configuration) ?? NSImage()
        image.isTemplate = true
        return image
    }
}
