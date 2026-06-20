import UIKit

enum ScreenRotation {

    private(set) static var allowedMask: UIInterfaceOrientationMask = .portrait

    static func enableAll() {
        set([.portrait, .landscapeLeft, .landscapeRight])
    }

    static func lockToPortrait() {
        set(.portrait)
    }

    private static func set(_ mask: UIInterfaceOrientationMask) {
        allowedMask = mask
        guard let scene = foregroundScene else { return }
        scene.requestGeometryUpdate(.iOS(interfaceOrientations: mask))
        scene.keyWindow?.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
    }

    private static var foregroundScene: UIWindowScene? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        return scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
    }
}
