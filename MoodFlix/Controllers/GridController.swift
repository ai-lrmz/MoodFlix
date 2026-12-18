import UIKit

class GridController: UIViewController, UICollectionViewDataSource,
  UICollectionViewDelegateFlowLayout
{
  @IBOutlet private weak var collectionView: UICollectionView!
  @IBOutlet private weak var spinner: UIActivityIndicatorView!
  var items: [MediaItem] = []
  var activeMood: Mood? { nil }
  override func viewDidLoad() {
    super.viewDidLoad()
    overrideUserInterfaceStyle = .dark
    collectionView.dataSource = self
    collectionView.delegate = self
    if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
      layout.estimatedItemSize = .zero
      layout.minimumInteritemSpacing = 12
      layout.minimumLineSpacing = 16
    }
  }
  func display(_ items: [MediaItem]) {
    self.items = items
    collectionView.reloadData()
  }
  func loading(_ active: Bool) {
    if active { spinner.startAnimating() } else { spinner.stopAnimating() }
  }
  func showError(_ error: Error, retry: @escaping () -> Void) {
    guard presentedViewController == nil else { return }
    let alert = UIAlertController(
      title: "Something went wrong", message: error.localizedDescription, preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: "Retry", style: .default) { _ in retry() })
    alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
    present(alert, animated: true)
  }
  func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int)
    -> Int
  { items.count }
  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath)
    -> UICollectionViewCell
  {
    let cell =
      collectionView.dequeueReusableCell(withReuseIdentifier: "MovieCell", for: indexPath)
      as! MovieCell
    cell.configure(with: items[indexPath.item])
    return cell
  }
  func collectionView(
    _ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,
    sizeForItemAt indexPath: IndexPath
  ) -> CGSize {
    CGSize(width: max(1, floor((collectionView.bounds.width - 12) / 2)), height: 270)
  }
  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    guard
      let detail = storyboard?.instantiateViewController(withIdentifier: "DetailViewController")
        as? DetailViewController
    else { return }
    detail.item = items[indexPath.item]
    detail.mood = activeMood
    navigationController?.pushViewController(detail, animated: true)
  }
}
