import UIKit
import GameController

/// Phone screen: a preview area (used when no display is connected) and a touch remote.
final class RemoteViewController: UIViewController {
    private let preview = UIView()
    private let status = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        status.textColor = .gray
        status.font = .preferredFont(forTextStyle: .footnote)
        status.textAlignment = .center
        status.numberOfLines = 0

        let pad = UIStackView(arrangedSubviews: [
            row([button("chevron.up") { Leanback.shared.tap(.up) }]),
            row([button("chevron.left") { Leanback.shared.tap(.left) },
                 button("circle.fill") { Leanback.shared.tap(.ok) },
                 button("chevron.right") { Leanback.shared.tap(.right) }]),
            row([button("chevron.down") { Leanback.shared.tap(.down) }]),
            row([button("arrow.uturn.backward") { Leanback.shared.tap(.back) },
                 button("playpause.fill") { Leanback.shared.playPause() },
                 button("arrow.clockwise") { Leanback.shared.load() }]),
        ])
        pad.axis = .vertical
        pad.spacing = 12
        pad.alignment = .center

        for v in [preview, status, pad] {
            v.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(v)
        }
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            preview.topAnchor.constraint(equalTo: safe.topAnchor),
            preview.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
            preview.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
            preview.heightAnchor.constraint(equalTo: safe.heightAnchor, multiplier: 0.35),
            status.topAnchor.constraint(equalTo: preview.bottomAnchor, constant: 8),
            status.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 16),
            status.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -16),
            pad.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            pad.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -16),
        ])

        Leanback.shared.phone = preview
        Leanback.shared.onDisplayChange = { [weak self] in self?.updateStatus() }
        updateStatus()
    }

    private func updateStatus() {
        if let screen = Leanback.shared.external?.window?.windowScene?.screen {
            let size = screen.nativeBounds.size
            status.text = "Display: \(Int(size.width))×\(Int(size.height)) @ \(screen.maximumFramesPerSecond) Hz"
        } else {
            status.text = "No external display"
        }
    }

    private func row(_ views: [UIView]) -> UIStackView {
        let stack = UIStackView(arrangedSubviews: views)
        stack.spacing = 12
        return stack
    }

    private func button(_ symbol: String, _ action: @escaping () -> Void) -> UIButton {
        var config = UIButton.Configuration.gray()
        config.image = UIImage(systemName: symbol)
        config.cornerStyle = .large
        config.baseForegroundColor = .white
        let button = UIButton(configuration: config, primaryAction: UIAction { _ in action() })
        button.widthAnchor.constraint(equalToConstant: 84).isActive = true
        button.heightAnchor.constraint(equalToConstant: 64).isActive = true
        return button
    }
}

/// Maps a game controller to Leanback keys. Holding a direction keeps the key down.
final class Controllers {
    static let shared = Controllers()

    func start() {
        NotificationCenter.default.addObserver(forName: .GCControllerDidConnect, object: nil, queue: .main) { [weak self] note in
            if let controller = note.object as? GCController { self?.attach(controller) }
        }
        GCController.controllers().forEach(attach)
    }

    private func attach(_ controller: GCController) {
        guard let pad = controller.extendedGamepad else { return }
        bind(pad.dpad.up, .up)
        bind(pad.dpad.down, .down)
        bind(pad.dpad.left, .left)
        bind(pad.dpad.right, .right)
        bind(pad.leftThumbstick.up, .up)
        bind(pad.leftThumbstick.down, .down)
        bind(pad.leftThumbstick.left, .left)
        bind(pad.leftThumbstick.right, .right)
        bind(pad.buttonA, .ok)
        bind(pad.buttonB, .back)
        pad.buttonX.pressedChangedHandler = { _, _, pressed in
            if pressed { Leanback.shared.playPause() }
        }
    }

    private func bind(_ input: GCControllerButtonInput, _ key: Key) {
        input.pressedChangedHandler = { _, _, pressed in
            Leanback.shared.send(key, down: pressed)
        }
    }
}
