import UIKit

protocol RatingDelegate: AnyObject { func didRate(_ rating: Int) }
class RatingViewController: UIViewController {
  @IBOutlet private weak var stars: UISegmentedControl!
  @IBOutlet private weak var heading: UILabel!
  weak var delegate: RatingDelegate?
  var rating = 4
  override func viewDidLoad() {
    super.viewDidLoad()
    overrideUserInterfaceStyle = .dark
    stars.selectedSegmentIndex = rating - 1
    update()
  }
  private func update() { heading.text = "Your rating: \(rating)/5" }
  @IBAction private func changed(_ sender: UISegmentedControl) {
    rating = sender.selectedSegmentIndex + 1
    update()
  }
  @IBAction private func save(_ sender: UIButton) {
    delegate?.didRate(rating)
    dismiss(animated: true)
  }
  @IBAction private func cancel(_ sender: UIButton) { dismiss(animated: true) }
}
