import Foundation
import Combine
import GameController
import CoreGraphics

/// Reads paired game controllers, including supported Nintendo Joy-Con controllers.
/// The prototype's movement and physics still need to consume these input values.
@MainActor
final class ControllerInputManager: ObservableObject {
    @Published private(set) var connectedNames: [String] = []
    @Published private(set) var leftStick = CGPoint.zero
    @Published private(set) var rightStick = CGPoint.zero
    @Published private(set) var buttonA = false
    @Published private(set) var buttonB = false
    @Published private(set) var leftTrigger = 0.0
    @Published private(set) var rightTrigger = 0.0
    @Published private(set) var motionReadings: [String: SIMD3<Float>] = [:]

    private var started = false
    var connectedCount: Int { connectedNames.count }

    var connectionSummary: String {
        connectedNames.isEmpty ? "Controller: not connected" :
            "Controller connected: " + connectedNames.joined(separator: ", ")
    }

    func start() {
        guard !started else { return }
        started = true
        NotificationCenter.default.addObserver(self, selector: #selector(controllerConnected(_:)), name: .GCControllerDidConnect, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(controllerDisconnected(_:)), name: .GCControllerDidDisconnect, object: nil)
        GCController.startWirelessControllerDiscovery {}
        GCController.controllers().forEach(configure)
        refreshNames()
    }

    @objc private func controllerConnected(_ notification: Notification) {
        guard let controller = notification.object as? GCController else { return }
        configure(controller)
        refreshNames()
    }

    @objc private func controllerDisconnected(_ notification: Notification) {
        refreshNames()
        if GCController.controllers().isEmpty {
            leftStick = .zero
            rightStick = .zero
            buttonA = false
            buttonB = false
            leftTrigger = 0
            rightTrigger = 0
            motionReadings.removeAll()
        }
    }

    private func configure(_ controller: GCController) {
        let name = controller.vendorName ?? "Game Controller"
        if let pad = controller.extendedGamepad {
            pad.valueChangedHandler = { [weak self] pad, _ in
                Task { @MainActor in
                    self?.leftStick = CGPoint(x: CGFloat(pad.leftThumbstick.xAxis.value), y: CGFloat(pad.leftThumbstick.yAxis.value))
                    self?.rightStick = CGPoint(x: CGFloat(pad.rightThumbstick.xAxis.value), y: CGFloat(pad.rightThumbstick.yAxis.value))
                    self?.buttonA = pad.buttonA.isPressed
                    self?.buttonB = pad.buttonB.isPressed
                    self?.leftTrigger = Double(pad.leftTrigger.value)
                    self?.rightTrigger = Double(pad.rightTrigger.value)
                }
            }
        } else if let pad = controller.microGamepad {
            pad.valueChangedHandler = { [weak self] pad, _ in
                Task { @MainActor in
                    self?.leftStick = CGPoint(x: CGFloat(pad.dpad.xAxis.value), y: CGFloat(pad.dpad.yAxis.value))
                    self?.buttonA = pad.buttonA.isPressed
                    self?.buttonB = pad.buttonX.isPressed
                }
            }
        }

        if let motion = controller.motion {
            motion.valueChangedHandler = { [weak self] motion in
                let gravity = motion.gravity
                let reading = SIMD3<Float>(Float(gravity.x), Float(gravity.y), Float(gravity.z))
                Task { @MainActor in self?.motionReadings[name] = reading }
            }
        }
    }

    private func refreshNames() {
        connectedNames = GCController.controllers().map { $0.vendorName ?? "Game Controller" }
    }
}
