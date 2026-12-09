import UIKit
import WebKit

/// Shows the bundled Emberwick game (web/index.html) full screen, sideways.
final class GameViewController: UIViewController, WKNavigationDelegate {
    private var web: WKWebView!
    private let selfTest = ProcessInfo.processInfo.arguments.contains("-selftest")

    override func loadView() {
        let cfg = WKWebViewConfiguration()
        cfg.allowsInlineMediaPlayback = true
        cfg.mediaTypesRequiringUserActionForPlayback = []
        cfg.websiteDataStore = .default()          // keeps progress, embers and skins
        web = WKWebView(frame: .zero, configuration: cfg)
        let bg = UIColor(red: 5 / 255, green: 2 / 255, blue: 10 / 255, alpha: 1)
        web.isOpaque = true
        web.backgroundColor = bg
        web.scrollView.backgroundColor = bg
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.scrollView.isScrollEnabled = false
        web.scrollView.bounces = false
        web.allowsLinkPreview = false
        web.navigationDelegate = self
        view = web
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        let dir = Bundle.main.resourceURL!.appendingPathComponent("web", isDirectory: true)
        let query = Bundle.main.object(forInfoDictionaryKey: "GameQuery") as? String ?? "?app=1"
        let page = URL(string: "index.html" + query, relativeTo: dir)!.absoluteURL
        web.loadFileURL(page, allowingReadAccessTo: dir)
        // Leaving the app pauses the game
        NotificationCenter.default.addObserver(forName: UIApplication.willResignActiveNotification, object: nil, queue: .main) { [weak self] _ in
            self?.web.evaluateJavaScript("window.emberPause&&window.emberPause()", completionHandler: nil)
        }
    }

    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .all }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }

    /// The game's own files open here; any other link opens in Safari.
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = action.request.url, !url.isFileURL else { return decisionHandler(.allow) }
        UIApplication.shared.open(url)
        decisionHandler(.cancel)
    }

    /// Used only by the automatic simulator test: reports whether saving works and the game started.
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        guard selfTest else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            let js = """
            (function(){var p=null;try{p=localStorage.getItem('emberwick-selftest');localStorage.setItem('emberwick-selftest','saved')}catch(e){p='error '+e}
            return 'previous='+p+' app='+document.documentElement.classList.contains('app')+' search='+location.search+' font='+document.fonts.check('20px "Lilita One"')+' play='+!!document.getElementById('bPlay')})()
            """
            webView.evaluateJavaScript(js) { result, error in
                print("SELFTEST \(result ?? "nil") \(error.map { "error=\($0)" } ?? "")")
                fflush(stdout)
            }
        }
    }
}
