import Foundation

/// **Single Responsibility**: solo conoce cómo hablar con la API remota.
final class RemoteDataSource {
    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.keyDecodingStrategy = .useDefaultKeys
        return d
    }()

    func characterByID(_ id: Int) async throws -> CharacterDTO {
        guard let url = URL(string: "https://rickandmortyapi.com/api/character/\(id)") else {
            throw APIError.invalidURL
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        try Self.ensureOK(response)
        do { return try decoder.decode(CharacterDTO.self, from: data) }
        catch { throw APIError.decoding }
    }

    func searchCharacterByName(_ name: String) async throws -> CharacterDTO {
        let encoded = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? name
        guard let url = URL(string: "https://rickandmortyapi.com/api/character/?name=\(encoded)") else {
            throw APIError.invalidURL
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        try Self.ensureOK(response)
        do {
            let res = try decoder.decode(CharacterSearchResponseDTO.self, from: data)
            guard let first = res.results.first else { throw APIError.emptyResults }
            return first
        } catch { throw APIError.decoding }
    }

    private static func ensureOK(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else { throw APIError.httpStatus(-1) }
        guard (200...299).contains(http.statusCode) else {
            if http.statusCode == 404 { throw APIError.notFound }
            throw APIError.httpStatus(http.statusCode)
        }
    }
}
