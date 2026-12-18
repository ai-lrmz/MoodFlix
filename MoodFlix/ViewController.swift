import UIKit

class ViewController: GridController, UISearchBarDelegate {
  @IBOutlet private weak var searchBar: UISearchBar!
  @IBOutlet private weak var moodCard: UIView!
  @IBOutlet private weak var logoLabel: UILabel!
  @IBOutlet private weak var category: UISegmentedControl!
  private let service = TMDBService()
  private var searchTask: DispatchWorkItem?
  private var requestNumber = 0
  override func viewDidLoad() {
    super.viewDidLoad()
    moodCard.layer.cornerRadius = 20
    searchBar.delegate = self
    let logo = NSMutableAttributedString(
      string: "Mood", attributes: [.foregroundColor: UIColor.white])
    logo.append(
      NSAttributedString(string: "Flix.", attributes: [.foregroundColor: UIColor.systemPink]))
    logoLabel.attributedText = logo
    load()
  }
  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    navigationController?.setNavigationBarHidden(true, animated: animated)
    tabBarController?.tabBar.tintColor = .systemPink
  }
  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    navigationController?.setNavigationBarHidden(false, animated: animated)
  }
  @IBAction private func chooseMood(_ sender: UIButton) {
    guard
      let vc = storyboard?.instantiateViewController(withIdentifier: "MoodViewController")
        as? MoodViewController
    else { return }
    navigationController?.pushViewController(vc, animated: true)
  }
  @IBAction private func categoryChanged(_ sender: UISegmentedControl) { load() }
  func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) { load() }
  func searchBarSearchButtonClicked(_ searchBar: UISearchBar) { searchBar.resignFirstResponder() }
  private func load() {
    searchTask?.cancel()
    requestNumber += 1
    let number = requestNumber
    let query = searchBar.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let index = category.selectedSegmentIndex
    loading(true)
    let work = DispatchWorkItem { [weak self] in
      guard let self else { return }
      self.service.browse(category: index, query: query) { [weak self] result in
        DispatchQueue.main.async {
          guard let self, self.requestNumber == number else { return }
          self.loading(false)
          switch result {
          case .success(let items): self.display(items)
          case .failure(let error):
            self.showError(error) { [weak self] in self?.load() }
          }
        }
      }
    }
    searchTask = work
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35, execute: work)
  }
}
