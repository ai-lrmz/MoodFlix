import UIKit
import WebKit

class TrailerViewController: UIViewController, WKNavigationDelegate {
  @IBOutlet private weak var webView: WKWebView!
  var item: MediaItem?
  private let service = TMDBService()
  override func viewDidLoad() {
    super.viewDidLoad()
    overrideUserInterfaceStyle = .dark
    webView.navigationDelegate = self
    load()
  }
  private func load() {
    guard let item else { return }
    webView.loadHTMLString(
      "<html><body style='background:#100d12;color:white'>Loading trailer...</body></html>",
      baseURL: nil)
    service.trailer(item) { [weak self] result in
      DispatchQueue.main.async {
        guard let self else { return }
        switch result {
        case .success(let video):
          let allowed = CharacterSet(
            charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-")
          guard !video.key.isEmpty, video.key.rangeOfCharacter(from: allowed.inverted) == nil else {
            self.showError(APIError.invalidURL)
            return
          }
          let html =
            "<html><meta name='viewport' content='width=device-width, initial-scale=1'><body style='margin:0;background:#100d12'><iframe width='100%' height='250' src='https://www.youtube.com/embed/\(video.key)?playsinline=1' allow='encrypted-media; fullscreen' allowfullscreen></iframe><p style='color:white'>Official trailer</p><a style='color:pink' href='https://www.youtube.com/watch?v=\(video.key)'>Open video here if embedding is unavailable</a></body></html>"
          self.webView.loadHTMLString(html, baseURL: URL(string: "https://moodflix.example/"))
        case .failure(let error): self.showError(error)
        }
      }
    }
  }
  private func showError(_ error: Error) {
    let alert = UIAlertController(
      title: "Trailer unavailable", message: error.localizedDescription, preferredStyle: .alert)
    alert.addAction(
      UIAlertAction(title: "Retry", style: .default) { [weak self] _ in self?.load() })
    alert.addAction(
      UIAlertAction(title: "Close", style: .cancel) { [weak self] _ in self?.dismiss(animated: true)
      })
    present(alert, animated: true)
  }
  @IBAction private func close(_ sender: UIButton) {
    webView.stopLoading()
    dismiss(animated: true)
  }
}
