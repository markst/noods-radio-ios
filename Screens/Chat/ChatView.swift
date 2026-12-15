import SwiftUI
import WebKit

/// The Chatango room the Noods site embeds.
struct ChatView: UIViewRepresentable {
  /// Extra room below the page. The keyboard's suggestion bar sits above the keyboard but isn't counted
  /// when the web view scrolls the focused field into view, so the field ends up underneath it.
  var extraBottomInset: CGFloat = 0

  static let html = #"""
  <!doctype html><html><head><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1">
  <style>html,body{margin:0;height:100%;background:#fff}</style></head><body>
  <script id="cid0020000391797166399" data-cfasync="false" async src="https://st.chatango.com/js/gz/emb.js" style="width:100%;height:100%;">{"handle":"noods-radio","arch":"js","styles":{"a":"FFFFFF","b":100,"c":"000000","d":"000000","k":"FFFFFF","l":"E8E7E6","m":"FFFFFF","n":"000000","p":"10","q":"FFFFFF","r":100,"surl":0,"showx":0,"useonm":1}}</script>
  </body></html>
  """#

  func makeUIView(context: Context) -> WKWebView {
    let webView = WKWebView()
    webView.isOpaque = false
    webView.backgroundColor = .white
    webView.scrollView.isScrollEnabled = true
    webView.scrollView.bounces = false
    webView.loadHTMLString(Self.html, baseURL: URL(string: "https://noodsradio.com"))
    return webView
  }

  func updateUIView(_ uiView: WKWebView, context: Context) {
    uiView.scrollView.contentInset.bottom = extraBottomInset
    uiView.scrollView.verticalScrollIndicatorInsets.bottom = extraBottomInset
  }
}
