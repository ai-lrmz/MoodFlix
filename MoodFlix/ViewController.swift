
import UIKit
import Kingfisher

class ViewController: UIViewController {

    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var moodCard: UIView!
    @IBOutlet weak var logoLabel: UILabel!

    private let service = TMDBService()
    private var items: [MediaItem] = []
    private var searchTask: DispatchWorkItem?

    private let backgroundColor = UIColor(
        red: 16.0 / 255,
        green: 13.0 / 255,
        blue: 18.0 / 255,
        alpha: 1
    )

    private let accentColor = UIColor(
        red: 233.0 / 255,
        green: 160.0 / 255,
        blue: 176.0 / 255,
        alpha: 1
    )

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        setupCollectionView()
        loadTrending()
    }

    // MARK: - UI

    private func setupUI() {
        overrideUserInterfaceStyle = .dark
        view.backgroundColor = backgroundColor

        moodCard.layer.cornerRadius = 20
        moodCard.clipsToBounds = true

        searchBar.searchBarStyle = .minimal
        searchBar.delegate = self
        searchBar.placeholder = "Search movies & series..."

        searchBar.searchTextField.backgroundColor = UIColor(
            red: 33.0 / 255,
            green: 27.0 / 255,
            blue: 36.0 / 255,
            alpha: 1
        )

        searchBar.searchTextField.textColor = .white

        let logo = NSMutableAttributedString(
            string: "Mood",
            attributes: [
                .foregroundColor: UIColor.white
            ]
        )

        logo.append(NSAttributedString(
            string: "Flix.",
            attributes: [
                .foregroundColor: accentColor
            ]
        ))

        logoLabel.attributedText = logo
    }

    // MARK: - Collection View

    private func setupCollectionView() {
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundColor = backgroundColor

        if let layout = collectionView.collectionViewLayout
            as? UICollectionViewFlowLayout {

            layout.estimatedItemSize = .zero
            layout.minimumInteritemSpacing = 12
            layout.minimumLineSpacing = 16
            layout.sectionInset = .zero
        }
    }

    // MARK: - Networking

    private func loadTrending() {
        service.fetchTrending { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }

                switch result {
                case .success(let items):
                    self.items = items
                    self.collectionView.reloadData()

                case .failure(let error):
                    self.showError(error)
                }
            }
        }
    }

    private func searchMovies(query: String) {
        service.search(query: query) { [weak self] result in
            DispatchQueue.main.async {
                guard let self,
                      self.searchBar.text?.trimmingCharacters(
                        in: .whitespacesAndNewlines
                      ) == query else { return }

                switch result {
                case .success(let items):
                    self.items = items
                    self.collectionView.reloadData()

                case .failure(let error):
                    self.showError(error)
                }
            }
        }
    }

    private func showError(_ error: Error) {
        let alert = UIAlertController(
            title: "Something went wrong",
            message: error.localizedDescription,
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(
            title: "Retry",
            style: .default
        ) { [weak self] _ in
            guard let self else { return }

            let query = self.searchBar.text?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

            if query.isEmpty {
                self.loadTrending()
            } else {
                self.searchMovies(query: query)
            }
        })

        alert.addAction(UIAlertAction(
            title: "Cancel",
            style: .cancel
        ))

        present(alert, animated: true)
    }
}

// MARK: - Collection View Data Source

extension ViewController: UICollectionViewDataSource {

    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        items.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {

        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "MovieCell",
            for: indexPath
        ) as! MovieCell

        cell.configure(with: items[indexPath.item])

        return cell
    }
}

// MARK: - Collection View Layout

extension ViewController: UICollectionViewDelegateFlowLayout {

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {

        let width = floor(
            (collectionView.bounds.width - 12) / 2
        )

        return CGSize(width: width, height: 270)
    }
}

// MARK: - Search Bar

extension ViewController: UISearchBarDelegate {

    func searchBar(
        _ searchBar: UISearchBar,
        textDidChange searchText: String
    ) {
        searchTask?.cancel()

        let query = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        if query.isEmpty {
            loadTrending()
            return
        }

        let task = DispatchWorkItem { [weak self] in
            self?.searchMovies(query: query)
        }

        searchTask = task

        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.5,
            execute: task
        )
    }

    func searchBarSearchButtonClicked(
        _ searchBar: UISearchBar
    ) {
        searchBar.resignFirstResponder()
    }
}
