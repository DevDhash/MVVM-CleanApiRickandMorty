import Foundation

/// **Caso de Uso**: orquesta la regla de negocio de búsqueda (incluye shortcut para Morty).
/// Mantiene a la VM simple y fácil de testear.
struct FetchCharacterRequest {
    let input: String // lo que escribe el usuario
}

protocol FetchCharacterUseCaseProtocol {
    func execute(_ request: FetchCharacterRequest) async throws -> CharacterDTO
}

final class FetchCharacterUseCase: FetchCharacterUseCaseProtocol {
    private let repository: CharactersRepository
    init(repository: CharactersRepository) { self.repository = repository }

    func execute(_ request: FetchCharacterRequest) async throws -> CharacterDTO {
        let raw = request.input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let id = Int(raw) else { throw APIError.notFound }
        return try await repository.getCharacterByID(id)
    }
}
