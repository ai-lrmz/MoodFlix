import UIKit

class MoodViewController: UIViewController {
  @IBOutlet private weak var status: UILabel!
  private var selected: Mood = .romantic
  private weak var selectedButton: UIButton?
  override func viewDidLoad() {
    super.viewDidLoad()
    overrideUserInterfaceStyle = .dark
    status.text = "Selected: 💗 Romantic"
  }
  @IBAction private func pick(_ sender: UIButton) {
    guard Mood.allCases.indices.contains(sender.tag) else { return }
    selected = Mood.allCases[sender.tag]
    selectedButton?.layer.borderWidth = 0
    sender.layer.borderWidth = 2
    sender.layer.borderColor = UIColor.systemPink.cgColor
    selectedButton = sender
    status.text = "Selected: \(selected.emoji) \(selected.rawValue)"
  }
  @IBAction private func match(_ sender: UIButton) { open(random: false) }
  @IBAction private func surprise(_ sender: UIButton) {
    selected = Mood.allCases.randomElement() ?? .happy
    open(random: true)
  }
  private func open(random: Bool) {
    guard
      let vc = storyboard?.instantiateViewController(
        withIdentifier: "RecommendationsViewController") as? RecommendationsViewController
    else { return }
    vc.mood = selected
    vc.random = random
    navigationController?.pushViewController(vc, animated: true)
  }
}
