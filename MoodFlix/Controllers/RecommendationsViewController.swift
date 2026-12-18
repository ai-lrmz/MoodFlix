import UIKit

class RecommendationsViewController: GridController {
  @IBOutlet private weak var heading: UILabel!
  @IBOutlet private weak var filter: UISegmentedControl!
  var mood: Mood = .romantic
  var random = false
  override var activeMood: Mood? { mood }
  private let service = TMDBService()
  private var requestNumber = 0
  override func viewDidLoad() {
    super.viewDidLoad()
    heading.text = "\(mood.emoji) \(mood.rawValue) • Your matches"
    load()
  }
  @IBAction private func filterChanged(_ sender: UISegmentedControl) {
    random = false
    load()
  }
  private func load() {
    requestNumber += 1
    let number = requestNumber
    let index = filter.selectedSegmentIndex
    loading(true)
    if index == 2 {
      service.recommendations(mood, tv: true) { [weak self] result in
        self?.finish(result, number: number)
      }
    } else {
      service.recommendations(mood, tv: false) { [weak self] result in
        guard let self else { return }
        if index == 1 {
          self.finish(result, number: number)
          return
        }
        switch result {
        case .failure: self.finish(result, number: number)
        case .success(let movies):
          self.service.recommendations(self.mood, tv: true) { [weak self] tvResult in
            switch tvResult {
            case .success(let series): self?.finish(.success(movies + series), number: number)
            case .failure(let error): self?.finish(.failure(error), number: number)
            }
          }
        }
      }
    }
  }

  private func finish(_ result: Result<[MediaItem], Error>, number: Int) {
    DispatchQueue.main.async { [weak self] in
      guard let self, self.requestNumber == number else { return }
      self.loading(false)
      switch result {
      case .success(let items):
        if self.random, let pick = items.randomElement() {
          self.display([pick])
        } else {
          self.display(items)
        }
      case .failure(let error):
        self.showError(error) { [weak self] in self?.load() }
      }
    }
  }
}
