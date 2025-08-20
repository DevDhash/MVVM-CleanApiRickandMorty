import Foundation

/// **Abstracción (POO)** + **D de SOLID**: la capa superior depende de esta interfaz, no de detalles.
protocol CharactersRepository {
    func getCharacterByID(_ id: Int) async throws -> CharacterDTO
    func searchCharacter(named name: String) async throws -> CharacterDTO
}

/// Implementación concreta que delega en el DataSource remoto.
/// **Open/Closed**: podemos agregar otra implementación (cache/local) sin tocar los consumidores.
final class CharactersRepositoryImpl: CharactersRepository {
    private let remote: RemoteDataSource
    init(remote: RemoteDataSource) { self.remote = remote }

    func getCharacterByID(_ id: Int) async throws -> CharacterDTO {
        try await remote.characterByID(id)
    }

    func searchCharacter(named name: String) async throws -> CharacterDTO {
        try await remote.searchCharacterByName(name)
    }
}
