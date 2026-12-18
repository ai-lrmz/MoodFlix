import Kingfisher
import UIKit

class DetailViewController: UIViewController, RatingDelegate {
  @IBOutlet private weak var poster: UIImageView!
  @IBOutlet private weak var titleLabel: UILabel!
  @IBOutlet private weak var meta: UILabel!
  @IBOutlet private weak var synopsis: UILabel!
  @IBOutlet private weak var saveButton: UIButton!
  @IBOutlet private weak var ratingButton: UIButton!
  @IBOutlet private weak var moodLabel: UILabel!
  var item: MediaItem?
  var mood: Mood?
  override func viewDidLoad() {
    super.viewDidLoad()
    overrideUserInterfaceStyle = .dark
    guard let item else { return }
    titleLabel.text = item.displayTitle
    var type = "Movie"
    if item.isTV { type = "Series" }
    meta.text = "★ \(item.ratingText) · \(item.year) · \(type)\n\(item.genreText)"
    if let overview = item.overview, !overview.isEmpty {
      synopsis.text = overview
    } else {
      synopsis.text = "No synopsis available."
    }
    if let mood = mood {
      moodLabel.text = "\(mood.emoji) Matches your \(mood.rawValue) mood"
      moodLabel.isHidden = false
    } else {
      moodLabel.isHidden = true
    }
    poster.layer.cornerRadius = 16
    poster.kf.setImage(
      with: item.backdropURL ?? item.posterURL, placeholder: UIImage(systemName: "film"))
    refresh()
  }
  private func refresh() {
    guard let item else { return }
    if Library.shared.contains(item) {
      saveButton.setTitle("Remove from Watchlist", for: .normal)
    } else {
      saveButton.setTitle("Add to Watchlist", for: .normal)
    }
    let rating = Library.shared.rating(item)
    if rating == 0 {
      ratingButton.setTitle("☆ Rate this title", for: .normal)
    } else {
      ratingButton.setTitle("Your rating: \(rating)/5 ★", for: .normal)
    }
  }
  @IBAction private func save(_ sender: UIButton) {
    guard let item else { return }
    Library.shared.toggle(item)
    refresh()
  }
  @IBAction private func rate(_ sender: UIButton) {
    guard let item,
      let vc = storyboard?.instantiateViewController(withIdentifier: "RatingViewController")
        as? RatingViewController
    else { return }
    vc.delegate = self
    vc.rating = max(1, Library.shared.rating(item))
    vc.modalPresentationStyle = .pageSheet
    if let sheet = vc.sheetPresentationController {
      sheet.detents = [.medium(), .large()]
      sheet.prefersGrabberVisible = true
    }
    present(vc, animated: true)
  }
  func didRate(_ rating: Int) {
    guard let item else { return }
    Library.shared.rate(item, value: rating)
    refresh()
  }
  @IBAction private func trailer(_ sender: UIButton) {
    guard let item,
      let vc = storyboard?.instantiateViewController(withIdentifier: "TrailerViewController")
        as? TrailerViewController
    else { return }
    vc.item = item
    present(vc, animated: true)
  }
}
