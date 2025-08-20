import UIKit

final class SearchViewController: UIViewController {
    private let viewModel: SearchViewModel

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.text = "HOLA" // EXACTO
        l.font = .systemFont(ofSize: 34, weight: .bold)
        l.textAlignment = .center
        return l
    }()

    private let nameField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Nombre del personaje"
        tf.borderStyle = .roundedRect
        tf.autocapitalizationType = .words
        tf.returnKeyType = .go
        return tf
    }()

    private let goButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("GO", for: .normal) // EXACTO
        b.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        b.backgroundColor = .systemBlue
        b.tintColor = .white
        b.layer.cornerRadius = 8
        b.contentEdgeInsets = .init(top: 12, left: 20, bottom: 12, right: 20)
        return b
    }()

    private let activity = UIActivityIndicatorView(style: .medium)

    private lazy var goRow: UIStackView = {
        activity.hidesWhenStopped = true
        let s = UIStackView(arrangedSubviews: [goButton, activity])
        s.axis = .horizontal
        s.alignment = .center
        s.spacing = 12
        return s
    }()

    private lazy var stack: UIStackView = {
        let s = UIStackView(arrangedSubviews: [titleLabel, nameField, goRow])
        s.axis = .vertical
        s.alignment = .fill
        s.spacing = 16
        return s
    }()

    init(viewModel: SearchViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupLayout()
        setupActions()
        bindVM()
    }

    private func setupLayout() {
        view.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
        nameField.heightAnchor.constraint(equalToConstant: 44).isActive = true
    }

    private func setupActions() {
        goButton.addTarget(self, action: #selector(onGo), for: .touchUpInside)
        nameField.delegate = self
    }

    private func bindVM() {
        viewModel.onStateChange = { [weak self] state in
            guard let self else { return }
            switch state {
            case .idle:
                self.setLoading(false)
            case .loading:
                self.setLoading(true)
            case .success(let character):
                self.setLoading(false)
                let vm = CharacterDetailViewModel(character: character)
                let vc = CharacterDetailViewController(viewModel: vm)
                self.navigationController?.pushViewController(vc, animated: true)
            case .error(let message):
                self.setLoading(false)
                self.showAlert(message: message)
            }
        }
    }

    @objc private func onGo() {
        view.endEditing(true)
        viewModel.searchTapped(input: nameField.text)
    }

    private func setLoading(_ loading: Bool) {
        goButton.isEnabled = !loading
        loading ? activity.startAnimating() : activity.stopAnimating()
        goButton.alpha = loading ? 0.6 : 1.0
    }

    private func showAlert(title: String = "Ups", message: String) {
        let ac = UIAlertController(title: title, message: message, preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "OK", style: .default))
        present(ac, animated: true)
    }
}

extension SearchViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        onGo()
        return true
    }
}
