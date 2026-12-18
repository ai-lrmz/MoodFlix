import UIKit

class WatchlistViewController: GridController {
  @IBOutlet private weak var heading: UILabel!
  @IBOutlet private weak var filter: UISegmentedControl!
  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    refresh()
  }
  @IBAction private func filterChanged(_ sender: UISegmentedControl) { refresh() }
  private func refresh() {
    let all = Library.shared.items
    if all.isEmpty {
      heading.text = "Your watchlist is empty"
    } else {
      heading.text = "\(all.count) saved titles"
    }
    var filtered: [MediaItem] = []
    for item in all {
      switch filter.selectedSegmentIndex {
      case 1:
        if !item.isTV { filtered.append(item) }
      case 2:
        if item.isTV { filtered.append(item) }
      default:
        filtered.append(item)
      }
    }
    display(filtered)
  }
}
