import Testing
import UniformTypeIdentifiers

@testable import RoyalVNCKitUI

@Suite("Keyboard toolbar layout")
struct KeyboardToolbarLayoutTests {
    @Test("Every key appears exactly once across two rows of eight")
    func everyKeyOnce() {
        let all = KeyboardToolbarLayout.rows.flatMap { $0 }
        #expect(KeyboardToolbarLayout.rows.map(\.count) == [8, 8])
        #expect(Set(all) == Set(KeyboardToolbarSlot.allCases))
        #expect(all.count == KeyboardToolbarSlot.allCases.count)
    }

    @Test("Paste stays one key at 1.3 and Disconnect stays at 1.8")
    func pasteAndDisconnectSlots() {
        #expect(KeyboardToolbarLayout.position(of: .paste).map { [$0.row, $0.column] } == [1, 3])
        #expect(KeyboardToolbarLayout.position(of: .disconnect).map { [$0.row, $0.column] } == [1, 8])
        #expect(KeyboardToolbarLayout.position(of: .command).map { [$0.row, $0.column] } == [2, 8])
    }
}

@Suite("Paste hold menu")
struct PasteHoldMenuTests {
    @Test("Holding Paste offers Paste image, Photos, Files, Camera in that order")
    func order() {
        #expect(PasteHoldMenu.items(clipboardHasImage: true) == [
            .pasteImage(enabled: true), .source(.photos), .source(.files), .source(.camera)
        ])
        #expect(PasteHoldMenu.items(clipboardHasImage: true).map(\.title) == [
            "Paste image", "Photos", "Files", "Camera"
        ])
    }

    @Test("Paste image is disabled, not hidden, with no image on the clipboard")
    func pasteImageDisabled() {
        #expect(PasteHoldMenu.items(clipboardHasImage: false).first == .pasteImage(enabled: false))
    }

    @Test("A device with no camera gets no Camera row")
    func noCamera() {
        let items = PasteHoldMenu.items(clipboardHasImage: true, cameraAvailable: false)
        #expect(!items.contains(.source(.camera)))
        #expect(items.count == 3)
    }

    @Test("Each row has its own accessibility identifier")
    func identifiers() {
        let ids = PasteHoldMenu.items(clipboardHasImage: true).map(\.accessibilityIdentifier)
        #expect(Set(ids).count == ids.count)
        #expect(ids.contains("vnc.paste.menu.paste-image"))
    }
}

@Suite("Clipboard image type")
struct ClipboardImageTypeTests {
    @Test("A stored format wins over a later image type")
    func storedFormatFirst() {
        let types = [UTType.utf8PlainText.identifier, UTType.heic.identifier, UTType.png.identifier]
        #expect(ClipboardImageType.bestImageType(in: types) == UTType.png.identifier)
    }

    @Test("Any other image type is used when no stored format is there")
    func anyImage() {
        #expect(ClipboardImageType.bestImageType(in: [UTType.gif.identifier]) == UTType.gif.identifier)
    }

    @Test("Text and URLs are not images")
    func notImages() {
        #expect(ClipboardImageType.bestImageType(in: [UTType.utf8PlainText.identifier, UTType.url.identifier]) == nil)
        #expect(ClipboardImageType.hasPlainText(in: [UTType.utf8PlainText.identifier]))
        #expect(!ClipboardImageType.hasPlainText(in: [UTType.png.identifier, UTType.url.identifier]))
    }
}
