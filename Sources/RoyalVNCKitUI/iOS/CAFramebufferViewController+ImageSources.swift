#if os(iOS)
import Foundation
import PhotosUI
import UIKit
import UniformTypeIdentifiers

/// Photos, Files and Camera for the Paste key's hold menu (musa, 2026-11-03, V-BAR). The pickers
/// are UIKit, presented by the session's own view controller, so the VNC UI stays in this package;
/// the host gets the picked bytes through ``FramebufferViewControllerImageDelegate``.
extension CAFramebufferViewController {
	/// Present the picker for `source`. The host also calls this from its own session menu.
	public func presentImageSource(_ source: FramebufferImageSource) {
		let picker: UIViewController
		switch source {
		case .photos:
			var configuration = PHPickerConfiguration()
			configuration.filter = .images
			configuration.selectionLimit = 1
			let photos = PHPickerViewController(configuration: configuration)
			photos.delegate = self
			picker = photos
		case .files:
			let files = UIDocumentPickerViewController(forOpeningContentTypes: [.image], asCopy: true)
			files.allowsMultipleSelection = false
			files.delegate = self
			picker = files
		case .camera:
			guard UIImagePickerController.isSourceTypeAvailable(.camera) else { return }
			let camera = UIImagePickerController()
			camera.sourceType = .camera
			camera.mediaTypes = [UTType.image.identifier]
			camera.delegate = self
			picker = camera
		}
		logger?.logDebug("[PASTE] presenting \(source.rawValue) picker")
		(presentedViewController ?? self).present(picker, animated: true)
	}

	fileprivate func deliverPicked(_ data: Data?, from source: FramebufferImageSource) {
		guard let data, !data.isEmpty else {
			logger?.logDebug("[PASTE] \(source.rawValue) picker returned nothing usable")
			return
		}
		framebufferViewControllerImageDelegate?.framebufferViewController(self, didPickImage: data, from: source)
	}
}

extension CAFramebufferViewController: PHPickerViewControllerDelegate {
	public func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
		picker.dismiss(animated: true)
		guard let provider = results.first?.itemProvider,
			  let type = ClipboardImageType.bestImageType(in: provider.registeredTypeIdentifiers) else { return }
		Task { @MainActor [weak self] in
			let data = await Self.loadData(provider, type: type)
			self?.deliverPicked(data, from: .photos)
		}
	}
}

extension CAFramebufferViewController: UIDocumentPickerDelegate {
	public func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
		guard let url = urls.first else { return }
		Task { @MainActor [weak self] in
			// asCopy: the file is this app's own copy, so no security scope is needed.
			let data = await Task.detached(priority: .userInitiated) { try? Data(contentsOf: url) }.value
			self?.deliverPicked(data, from: .files)
		}
	}
}

extension CAFramebufferViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
	private static let cameraJPEGQuality: CGFloat = 0.95

	public func imagePickerController(
		_ picker: UIImagePickerController,
		didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
	) {
		picker.dismiss(animated: true)
		let image = info[.originalImage] as? UIImage
		deliverPicked(image?.jpegData(compressionQuality: Self.cameraJPEGQuality), from: .camera)
	}

	public func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
		picker.dismiss(animated: true)
	}
}

/// Lab hook for the device proof: a host launched with `-lab_seed_pasteboard_image` puts a known
/// 640 × 400 PNG on the clipboard, so the proof needs no taps through Photos. The Cat calls it
/// only from DEBUG builds.
public enum PasteboardLab {
	public static let seedArgument = "-lab_seed_pasteboard_image"
	public static let seedSize = CGSize(width: 640, height: 400)

	@MainActor
	public static func seedPasteboardIfRequested(arguments: [String] = ProcessInfo.processInfo.arguments) {
		guard arguments.contains(seedArgument) else { return }
		let format = UIGraphicsImageRendererFormat()
		format.scale = 1
		let image = UIGraphicsImageRenderer(size: seedSize, format: format).image { context in
			UIColor.systemTeal.setFill()
			context.fill(CGRect(origin: .zero, size: seedSize))
			UIColor.white.setFill()
			context.fill(CGRect(x: 40, y: 40, width: 200, height: 120))
		}
		guard let png = image.pngData() else { return }
		UIPasteboard.general.setData(png, forPasteboardType: UTType.png.identifier)
	}
}
#endif
