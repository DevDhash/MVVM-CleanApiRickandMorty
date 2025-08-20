import Foundation

enum SearchState {
    case idle
    case loading
    case success(CharacterDTO)
    case error(String)
}

/// **SRP**: solo lógica de presentación de la pantalla de búsqueda.
/// Depende del **UseCase** (no del repo/servicio directo) → **DIP**.
@MainActor
final class SearchViewModel {
    private let fetchCharacter: FetchCharacterUseCaseProtocol
    var onStateChange: ((SearchState) -> Void)?

    init(fetchCharacter: FetchCharacterUseCaseProtocol) {
        self.fetchCharacter = fetchCharacter
    }

    func searchTapped(input text: String?) {
        let input = text ?? ""
        onStateChange?(.loading)

        Task {
            do {
                let character = try await fetchCharacter.execute(.init(input: input))
                onStateChange?(.success(character))
            } catch {
                let msg = (error as? LocalizedError)?.errorDescription ?? "Ocurrió un problema. Intenta de nuevo."
                onStateChange?(.error(msg))
            }
        }
    }
}
