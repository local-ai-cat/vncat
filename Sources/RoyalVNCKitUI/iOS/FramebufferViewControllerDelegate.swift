#if os(iOS)
import Foundation
import UIKit

import RoyalVNCKit

public protocol FramebufferViewControllerDelegate: AnyObject {
	func framebufferViewControllerDidRequestDisconnect(_ framebufferViewController: FramebufferViewController)
	
	func framebufferViewController(_ framebufferViewController: FramebufferViewController,
						 mouseDidMove mousePosition: CGPoint)
	
	func framebufferViewController(_ framebufferViewController: FramebufferViewController,
						 mouseDownAt mousePosition: CGPoint)
	
	func framebufferViewController(_ framebufferViewController: FramebufferViewController,
						 mouseUpAt mousePosition: CGPoint)
	
	func framebufferViewController(_ framebufferViewController: FramebufferViewController,
						 rightMouseDownAt mousePosition: CGPoint)
	
	func framebufferViewController(_ framebufferViewController: FramebufferViewController,
						 rightMouseUpAt mousePosition: CGPoint)
	
	func framebufferViewController(_ framebufferViewController: FramebufferViewController,
						 scrollDelta: CGPoint,
						 mousePosition: CGPoint)
	
	func framebufferViewController(_ framebufferViewController: FramebufferViewController,
						 keyDown key: VNCKeyCode)
	
	func framebufferViewController(_ framebufferViewController: FramebufferViewController,
						 keyUp key: VNCKeyCode)

	func framebufferViewControllerDidRequestPaste(_ framebufferViewController: FramebufferViewController,
												  text: String)
}

/// The image half of the session's Paste key, kept apart from
/// ``FramebufferViewControllerDelegate`` on purpose: a host adopts it
/// explicitly, so a pin that drops it breaks the host's compile instead of
/// silently turning image paste back into nothing (it did once: Cat merge
/// `2ac7cd220` reverted vncat `6d14f86` and every alpha shipped without it).
public protocol FramebufferViewControllerImageDelegate: AnyObject {
	/// Paste with an image on the local clipboard. RFB has no image clipboard
	/// the targeted servers accept, so the host moves `imageData` to the
	/// remote pasteboard itself (any ImageIO-readable format) and then sends
	/// the paste chord.
	func framebufferViewController(_ framebufferViewController: FramebufferViewController,
								   didPasteImage imageData: Data)

	/// An image picked from Photos, Files or Camera (the Paste key's hold
	/// menu, or the host's own call to `presentImageSource`). The host sends it
	/// to the remote and lets the person choose where to paste it.
	func framebufferViewController(_ framebufferViewController: FramebufferViewController,
								   didPickImage imageData: Data,
								   from source: FramebufferImageSource)
}

#endif
