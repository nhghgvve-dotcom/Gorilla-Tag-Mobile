import SwiftUI
import SceneKit
import GameController

@main
struct GorillaTagMobileApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

struct ContentView: View {
    @State private var playMode = "Touchscreen"
    @StateObject private var controllers = ControllerInputManager()

    var body: some View {
        ZStack {
            ForestPrototypeView()
                .ignoresSafeArea()

            VStack(spacing: 14) {
                Spacer()

                Text("GORILLA TAG")
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .tracking(2)
                Text("MOBILE")
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .tracking(8)
                    .foregroundStyle(.green)

                Text("Choose how you want to play")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.top, 12)

                HStack(spacing: 10) {
                    modeButton("Touchscreen", symbol: "hand.draw")
                    modeButton("Phone VR", symbol: "visionpro")
                }
                .padding(.horizontal, 24)

                Text(controllers.connectionSummary)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(controllers.connectedCount > 0 ? .green : .white.opacity(0.65))
                    .padding(.top, 4)

                Text("Pair Joy-Cons in iPhone Settings → Bluetooth")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.6))

                Text("Early prototype • Forest test scene")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.65))
                    .padding(.top, 8)
                    .padding(.bottom, 28)
            }
            .padding(.top, 40)
            .foregroundStyle(.white)
            .onAppear { controllers.start() }
        }
    }

    private func modeButton(_ title: String, symbol: String) -> some View {
        Button {
            playMode = title
        } label: {
            Label(title, systemImage: symbol)
                .font(.system(size: 14, weight: .bold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(playMode == title ? Color.green.opacity(0.85) : Color.black.opacity(0.55))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(.white.opacity(playMode == title ? 0.9 : 0.25), lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
    }
}

struct ForestPrototypeView: UIViewRepresentable {
    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = makeScene()
        view.backgroundColor = UIColor(red: 0.035, green: 0.09, blue: 0.075, alpha: 1)
        view.allowsCameraControl = true
        view.autoenablesDefaultLighting = true
        view.antialiasingMode = .multisampling4X
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {}

    private func makeScene() -> SCNScene {
        let scene = SCNScene()
        scene.rootNode.addChildNode(makeGround())

        let camera = SCNCamera()
        camera.fieldOfView = 68
        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 2.2, 8)
        cameraNode.eulerAngles.x = -0.12
        scene.rootNode.addChildNode(cameraNode)

        let green = UIColor(red: 0.12, green: 0.34, blue: 0.19, alpha: 1)
        let bark = UIColor(red: 0.24, green: 0.15, blue: 0.09, alpha: 1)
        for index in 0..<13 {
            let x = Float((index % 5) - 2) * 3.1
            let z = Float((index / 5) * -4 - 5)
            let trunk = SCNCylinder(radius: 0.28, height: 4.2)
            trunk.firstMaterial?.diffuse.contents = bark
            let trunkNode = SCNNode(geometry: trunk)
            trunkNode.position = SCNVector3(x, 2.1, z)
            scene.rootNode.addChildNode(trunkNode)

            let crown = SCNSphere(radius: 1.55)
            crown.firstMaterial?.diffuse.contents = green
            let crownNode = SCNNode(geometry: crown)
            crownNode.position = SCNVector3(x, 4.2, z)
            scene.rootNode.addChildNode(crownNode)
        }

        let light = SCNNode()
        light.light = SCNLight()
        light.light?.type = .omni
        light.light?.intensity = 950
        light.position = SCNVector3(0, 8, 5)
        scene.rootNode.addChildNode(light)
        return scene
    }

    private func makeGround() -> SCNNode {
        let floor = SCNFloor()
        floor.reflectivity = 0
        floor.firstMaterial?.diffuse.contents = UIColor(red: 0.12, green: 0.23, blue: 0.13, alpha: 1)
        let node = SCNNode(geometry: floor)
        node.position.y = -0.15
        return node
    }
}
