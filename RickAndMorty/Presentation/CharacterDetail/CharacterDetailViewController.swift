import UIKit

final class CharacterDetailViewController: UIViewController {
    private let viewModel: CharacterDetailViewModel

    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.clipsToBounds = true
        iv.backgroundColor = .secondarySystemBackground
        iv.layer.cornerRadius = 12
        return iv
    }()

    private let nameLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 22, weight: .semibold)
        l.textAlignment = .center
        l.numberOfLines = 0
        return l
    }()

    private let ageLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 17, weight: .regular)
        l.textAlignment = .center
        return l
    }()

    private let speciesLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 17, weight: .regular)
        l.textAlignment = .center
        return l
    }()

    private lazy var stack: UIStackView = {
        let s = UIStackView(arrangedSubviews: [imageView, nameLabel, ageLabel, speciesLabel])
        s.axis = .vertical
        s.alignment = .fill
        s.spacing = 16
        return s
    }()

    init(viewModel: CharacterDetailViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupLayout()
        configure()
        loadRemoteImage()
    }

    private func setupLayout() {
        view.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
        imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor, multiplier: 0.75).isActive = true
    }

    private func configure() {
        let data = viewModel.viewData
        nameLabel.text = data.name
        ageLabel.text = data.ageText
        speciesLabel.text = data.speciesText
    }

    private func loadRemoteImage() {
        guard let url = viewModel.viewData.imageURL else { return }
        Task { [weak self] in
            guard let self else { return }
            do {
                let (data, response) = try await URLSession.shared.data(from: url)
                guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode),
                      let img = UIImage(data: data) else { return }
                await MainActor.run { self.imageView.image = img }
            } catch {
                #if DEBUG
                print("Image download error:", error)
                #endif
            }
        }
    }
}
