
import UIKit
import Kingfisher

class MovieCell: UICollectionViewCell {

    @IBOutlet weak var posterImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var yearLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()

        posterImageView.layer.cornerRadius = 14
        posterImageView.clipsToBounds = true
        posterImageView.contentMode = .scaleAspectFill
    }

    func configure(with item: MediaItem) {
        titleLabel.text = item.displayTitle
        yearLabel.text = item.year

        posterImageView.kf.setImage(
            with: item.posterURL,
            placeholder: UIImage(systemName: "film")
        )
    }

    override func prepareForReuse() {
        super.prepareForReuse()

        posterImageView.kf.cancelDownloadTask()
        posterImageView.image = nil
        titleLabel.text = nil
        yearLabel.text = nil
    }
}
