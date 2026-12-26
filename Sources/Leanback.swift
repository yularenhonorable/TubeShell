import UIKit
import WebKit

enum Key {
    case up, down, left, right, ok, back

    var js: (key: String, code: Int) {
        switch self {
        case .left: return ("ArrowLeft", 37)
        case .up: return ("ArrowUp", 38)
        case .right: return ("ArrowRight", 39)
        case .down: return ("ArrowDown", 40)
        case .ok: return ("Enter", 13)
        case .back: return ("Escape", 27)
        }
    }
}

/// Owns the single web view and moves it between the phone and the external display.
final class Leanback: NSObject {
    static let shared = Leanback()

    // Console user agent. Without it youtube.com/tv redirects to the desktop site.
    private static let userAgent = "Mozilla/5.0 (PS4; Leanback Shell) Cobalt/26.lts.0-qa; compatible;"

    // iPhone WebKit only has ManagedMediaSource, but the TV player looks for MediaSource.
    // MMS also requires remote playback to be disabled on the video element.
    private static let mediaSourceShim = """
    (() => {
      if (window.MediaSource || !window.ManagedMediaSource) return;
      window.MediaSource = window.ManagedMediaSource;
      const create = Document.prototype.createElement;
      Document.prototype.createElement = function (...args) {
        const el = create.apply(this, args);
        if (el instanceof HTMLMediaElement) el.disableRemotePlayback = true;
        return el;
      };
    })();
    """

    let web: WKWebView
    weak var phone: UIView? { didSet { place() } }
    weak var external: UIView? { didSet { place(); onDisplayChange?() } }
    var onDisplayChange: (() -> Void)?

    private override init() {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.defaultWebpagePreferences.preferredContentMode = .desktop
        config.allowsAirPlayForMediaPlayback = false
        config.userContentController.addUserScript(WKUserScript(
            source: Self.mediaSourceShim, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        web = WKWebView(frame: .zero, configuration: config)
        super.init()
        web.customUserAgent = Self.userAgent
        web.isOpaque = false
        web.backgroundColor = .black
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.scrollView.isScrollEnabled = false
        load()
    }

    func load() {
        web.load(URLRequest(url: URL(string: "https://www.youtube.com/tv")!))
    }

    private func place() {
        guard let target = external ?? phone, web.superview !== target else { return }
        web.removeFromSuperview()
        web.frame = target.bounds
        web.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        target.addSubview(web)
    }

    func send(_ key: Key, down: Bool) {
        let (name, code) = key.js
        let type = down ? "keydown" : "keyup"
        web.evaluateJavaScript("""
        (() => {
          const e = new KeyboardEvent('\(type)', {key: '\(name)', code: '\(name)', bubbles: true, cancelable: true});
          Object.defineProperty(e, 'keyCode', {get: () => \(code)});
          Object.defineProperty(e, 'which', {get: () => \(code)});
          (document.activeElement || document.body).dispatchEvent(e);
        })();
        """)
    }

    func tap(_ key: Key) {
        send(key, down: true)
        send(key, down: false)
    }

    func playPause() {
        web.evaluateJavaScript("{const v = document.querySelector('video'); if (v) v.paused ? v.play() : v.pause();}")
    }
}
