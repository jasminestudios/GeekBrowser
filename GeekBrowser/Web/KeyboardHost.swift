import SwiftUI
import UIKit

/// Hosts the whole app UI in a `UIHostingController` that is itself the first
/// responder and provides the keyboard-browsing key commands at the ROOT of the
/// responder chain. This is what finally makes keyboard browsing work in
/// SwiftUI: command discovery walks up from whatever is focused (web view, a
/// page field, nothing) to this root controller, so commands fire regardless —
/// while edit mode returns only Escape so text fields type normally.
struct KeyboardHost<Content: View>: UIViewControllerRepresentable {
    let router: KeyboardRouter
    @ViewBuilder var content: () -> Content

    func makeUIViewController(context: Context) -> KeyboardHostingController<Content> {
        let controller = KeyboardHostingController(rootView: content())
        controller.router = router
        router.onModeChanged = { [weak controller] in controller?.refreshResponder() }
        return controller
    }

    func updateUIViewController(_ controller: KeyboardHostingController<Content>, context: Context) {
        controller.rootView = content()
        controller.refreshResponder()
    }
}

final class KeyboardHostingController<Content: View>: UIHostingController<Content> {
    var router: KeyboardRouter?

    override var canBecomeFirstResponder: Bool { true }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        refreshResponder()
    }

    func refreshResponder() {
        // Hold first responder unless a field is being edited (then let it type).
        if router?.mode == .edit {
            if isFirstResponder { resignFirstResponder() }
        } else if !isFirstResponder {
            becomeFirstResponder()
        }
    }

    override var keyCommands: [UIKeyCommand]? {
        let esc = UIKeyCommand(input: UIKeyCommand.inputEscape, modifierFlags: [], action: #selector(escape))
        switch router?.mode {
        case .edit:
            return [esc]
        case .link:
            return [
                esc,
                UIKeyCommand(input: "\r", modifierFlags: [], action: #selector(openHint)),
                UIKeyCommand(input: "\u{8}", modifierFlags: [], action: #selector(deleteHint)),
            ] + "abcdefghijklmnopqrstuvwxyz0123456789".map {
                UIKeyCommand(input: String($0), modifierFlags: [], action: #selector(hintKey(_:)))
            }
        default:
            return viewCommands() + [esc]
        }
    }

    private func k(_ input: String, _ flags: UIKeyModifierFlags, _ sel: Selector) -> UIKeyCommand {
        let c = UIKeyCommand(input: input, modifierFlags: flags, action: sel)
        if #available(iOS 15.0, *) { c.wantsPriorityOverSystemBehavior = true }
        return c
    }

    private func viewCommands() -> [UIKeyCommand] {
        [
            k("f", [], #selector(hint)),
            k("f", [.shift], #selector(hintNewTab)),
            k("j", [], #selector(down)), k("k", [], #selector(up)),
            k("h", [], #selector(left)), k("l", [], #selector(right)),
            k("d", [], #selector(halfDown)), k("u", [], #selector(halfUp)),
            k("g", [.shift], #selector(bottom)),
            k("r", [], #selector(reloadCmd)),
            k("t", [], #selector(newTabCmd)),
            k("w", [], #selector(nextTabCmd)), k("q", [], #selector(prevTabCmd)),
            k("x", [], #selector(closeTabCmd)),
            k("h", [.shift], #selector(backCmd)), k("l", [.shift], #selector(forwardCmd)),
        ]
    }

    @objc private func hint() { router?.hint() }
    @objc private func hintNewTab() { router?.hintNewTab() }
    @objc private func escape() { router?.escape() }
    @objc private func openHint() { router?.openHint() }
    @objc private func deleteHint() { router?.deleteHint() }
    @objc private func hintKey(_ s: UIKeyCommand) { if let i = s.input { router?.typeHint(i) } }
    @objc private func reloadCmd() { router?.reload() }
    @objc private func newTabCmd() { router?.newTab() }
    @objc private func closeTabCmd() { router?.closeTab() }
    @objc private func nextTabCmd() { router?.nextTab() }
    @objc private func prevTabCmd() { router?.prevTab() }
    @objc private func backCmd() { router?.back() }
    @objc private func forwardCmd() { router?.forward() }
    @objc private func location() { router?.openLocation() }
    @objc private func down() { router?.scroll(0, 0.8) }
    @objc private func up() { router?.scroll(0, -0.8) }
    @objc private func left() { router?.scroll(-0.8, 0) }
    @objc private func right() { router?.scroll(0.8, 0) }
    @objc private func halfDown() { router?.scroll(0, 0.5) }
    @objc private func halfUp() { router?.scroll(0, -0.5) }
    @objc private func bottom() { router?.scrollToBottom() }
}
