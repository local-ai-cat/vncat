import Foundation
import UniformTypeIdentifiers

/// One key on the session's above-keyboard bar.
public enum KeyboardToolbarSlot: String, CaseIterable, Sendable {
    case cursor
    case keyboard
    case paste
    case missionControl
    case appExpose
    case escape
    case tab
    case disconnect
    case left
    case up
    case down
    case right
    case shift
    case control
    case option
    case command
}

/// The bar's two rows as data, so the order is tested rather than read off
/// `setupToolbar()`. Row 1 is session commands, row 2 is keys and modifiers.
///
/// Paste is one key (musa, 2026-11-03, V-BAR): a tap pastes what the phone's
/// clipboard holds, text or image; holding it opens ``PasteHoldMenu``.
/// Disconnect stays at the end of row 1.
public enum KeyboardToolbarLayout {
    public static let commandRow: [KeyboardToolbarSlot] = [
        .cursor, .keyboard, .paste, .missionControl,
        .appExpose, .escape, .tab, .disconnect
    ]

    public static let keyRow: [KeyboardToolbarSlot] = [
        .left, .up, .down, .right,
        .shift, .control, .option, .command
    ]

    public static var rows: [[KeyboardToolbarSlot]] { [commandRow, keyRow] }

    /// One-based row and column, the way the deck names slots ("1.3").
    public static func position(of slot: KeyboardToolbarSlot) -> (row: Int, column: Int)? {
        for (rowIndex, row) in rows.enumerated() {
            if let column = row.firstIndex(of: slot) {
                return (rowIndex + 1, column + 1)
            }
        }
        return nil
    }
}

/// Where an image for the Mac can come from, besides the clipboard.
public enum FramebufferImageSource: String, CaseIterable, Sendable {
    case photos
    case files
    case camera
}

/// One row of the menu that holding Paste opens.
public enum PasteHoldMenuItem: Equatable, Sendable {
    /// Send the image on the phone's clipboard. Disabled when there is none.
    case pasteImage(enabled: Bool)
    case source(FramebufferImageSource)

    public var title: String {
        switch self {
        case .pasteImage: "Paste image"
        case .source(.photos): "Photos"
        case .source(.files): "Files"
        case .source(.camera): "Camera"
        }
    }

    public var systemImage: String {
        switch self {
        case .pasteImage: "doc.on.clipboard"
        case .source(.photos): "photo.on.rectangle"
        case .source(.files): "folder"
        case .source(.camera): "camera"
        }
    }

    public var accessibilityIdentifier: String {
        switch self {
        case .pasteImage: "vnc.paste.menu.paste-image"
        case .source(let source): "vnc.paste.menu.\(source.rawValue)"
        }
    }
}

public enum PasteHoldMenu {
    /// The menu in musa's order: Paste image, Photos, Files, Camera. Camera is
    /// left out where the device has none, never shown dead.
    public static func items(clipboardHasImage: Bool, cameraAvailable: Bool = true) -> [PasteHoldMenuItem] {
        var items: [PasteHoldMenuItem] = [.pasteImage(enabled: clipboardHasImage), .source(.photos), .source(.files)]
        if cameraAvailable {
            items.append(.source(.camera))
        }
        return items
    }
}

/// Which stored representation of a pasted item to send as the image.
public enum ClipboardImageType {
    /// Stored formats first, so nothing is re-encoded twice; then anything else
    /// that is an image.
    public static let preferred: [UTType] = [.png, .jpeg, .heic, .tiff]

    public static func bestImageType(in registeredTypeIdentifiers: [String]) -> String? {
        for type in preferred where registeredTypeIdentifiers.contains(type.identifier) {
            return type.identifier
        }
        return registeredTypeIdentifiers.first { identifier in
            UTType(identifier)?.conforms(to: .image) == true
        }
    }

    /// Whether the item carries text a paste should prefer (``ClipboardPastePlan``).
    public static func hasPlainText(in registeredTypeIdentifiers: [String]) -> Bool {
        registeredTypeIdentifiers.contains { identifier in
            UTType(identifier)?.conforms(to: .plainText) == true
        }
    }
}
