import SwiftUI
import UIKit

/// Actions the keyboard layer can invoke (wired to the view model / current tab).
struct KeyboardActions {
    var newTab: () -> Void = {}
    var closeTab: () -> Void = {}
    var nextTab: () -> Void = {}
    var prevTab: () -> Void = {}
    var focusAddress: () -> Void = {}
    var reload: () -> Void = {}
    var goBack: () -> Void = {}
    var goForward: () -> Void = {}
}

/// SwiftUI host for the hardware-keyboard responder. Drives keyboard browsing
/// (Vimium-style) for the active tab: `f`/`F` link hints, `j/k/h/l` scroll,
/// `r` reload, `t` new tab, `w/q` tab switch, `x` close, `H/L` back/forward,
/// `Cmd-L` address bar; and in link mode, typed characters filter/follow hints.
///
/// NOTE: hardware-key delivery (UIKeyCommand/pressesBegan) can't be exercised by
/// headless tests — verify manually with a hardware keyboard in the simulator.
struct KeyInputView: UIViewRepresentable {
    var tab: TabModel?
    /// Whether the address bar is being edited — when true the key layer must
    /// never hold first responder (or it would steal the user's typing).
    var isEditing: Bool
    var actions: KeyboardActions

    func makeUIView(context: Context) -> KeyInputUIView {
        let view = KeyInputUIView()
        view.actions = actions
        view.tab = tab
        return view
    }

    func updateUIView(_ view: KeyInputUIView, context: Context) {
        view.tab = tab
        view.actions = actions
        // Only drive keyboard browsing on a loaded page — never on the empty
        // start page (where the address field is the focus) or while editing.
        let hasPage = !(tab?.urlString.isEmpty ?? true)
        let shouldHoldKeys = hasPage && !isEditing && tab?.mode != .edit
        if shouldHoldKeys {
            if !view.isFirstResponder { DispatchQueue.main.async { view.becomeFirstResponder() } }
        } else if view.isFirstResponder {
            view.resignFirstResponder()
        }
    }
}

final class KeyInputUIView: UIView {
    weak var tab: TabModel?
    var actions = KeyboardActions()

    override var canBecomeFirstResponder: Bool { true }

    override var keyCommands: [UIKeyCommand]? {
        let esc = UIKeyCommand(input: UIKeyCommand.inputEscape, modifierFlags: [], action: #selector(escape))
        if tab?.mode == .link {
            // In link mode, plain letters are captured by pressesBegan; only
            // these control keys are commands.
            return [
                esc,
                UIKeyCommand(input: "\r", modifierFlags: [], action: #selector(openHint)),
                UIKeyCommand(input: "\u{8}", modifierFlags: [], action: #selector(deleteHint)),
            ]
        }
        func cmd(_ input: String, _ flags: UIKeyModifierFlags = [], _ sel: Selector) -> UIKeyCommand {
            UIKeyCommand(input: input, modifierFlags: flags, action: sel)
        }
        return [
            cmd("f", [], #selector(hint)),
            cmd("F", [.shift], #selector(hintNewTab)),
            cmd("j", [], #selector(scrollDown)),
            cmd("k", [], #selector(scrollUp)),
            cmd("h", [], #selector(scrollLeft)),
            cmd("l", [], #selector(scrollRight)),
            cmd("r", [], #selector(reload)),
            cmd("t", [], #selector(newTab)),
            cmd("w", [], #selector(nextTab)),
            cmd("q", [], #selector(prevTab)),
            cmd("x", [], #selector(closeTab)),
            cmd("h", [.shift], #selector(goBack)),
            cmd("l", [.shift], #selector(goForward)),
            cmd("l", [.command], #selector(openLocation)),
            esc,
        ]
    }

    // MARK: link mode typing

    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        guard tab?.mode == .link else { super.pressesBegan(presses, with: event); return }
        for press in presses {
            guard let key = press.key else { continue }
            let chars = key.charactersIgnoringModifiers
            if chars.count == 1, let scalar = chars.unicodeScalars.first,
               CharacterSet.alphanumerics.contains(scalar) {
                tab?.typeLinkHint(chars)
            }
        }
    }

    // MARK: actions

    @objc private func hint() { tab?.enterLinkHints(newTab: false) }
    @objc private func hintNewTab() { tab?.enterLinkHints(newTab: true) }
    @objc private func escape() {
        if tab?.mode == .link { tab?.exitLinkHints() }
    }
    @objc private func openHint() { tab?.openSelectedHint() }
    @objc private func deleteHint() { tab?.deleteLinkHint() }

    @objc private func reload() { actions.reload() }
    @objc private func newTab() { actions.newTab() }
    @objc private func closeTab() { actions.closeTab() }
    @objc private func nextTab() { actions.nextTab() }
    @objc private func prevTab() { actions.prevTab() }
    @objc private func goBack() { actions.goBack() }
    @objc private func goForward() { actions.goForward() }
    @objc private func openLocation() { actions.focusAddress() }

    @objc private func scrollDown() { scroll(dy: 0.8) }
    @objc private func scrollUp() { scroll(dy: -0.8) }
    @objc private func scrollLeft() { scroll(dx: -0.8) }
    @objc private func scrollRight() { scroll(dx: 0.8) }

    private func scroll(dx: CGFloat = 0, dy: CGFloat = 0) {
        guard let scrollView = tab?.webView.scrollView else { return }
        let target = CGPoint(
            x: scrollView.contentOffset.x + dx * scrollView.bounds.width,
            y: scrollView.contentOffset.y + dy * scrollView.bounds.height)
        scrollView.setContentOffset(target, animated: true)
    }
}
