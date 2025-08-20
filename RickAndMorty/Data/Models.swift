import Foundation

// DTOs que vienen de la API
struct CharacterDTO: Decodable {
    let id: Int
    let name: String
    let species: String
    let image: String
}

struct CharacterSearchResponseDTO: Decodable {
    let results: [CharacterDTO]
}

enum APIError: LocalizedError {
    case invalidURL
    case httpStatus(Int)
    case decoding
    case notFound
    case emptyResults

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "URL inválida."
        case .httpStatus(let code):
            if code == 404 { return "No se encontró el recurso (404)." }
            return "Error de servidor (\(code))."
        case .decoding: return "No se pudo interpretar la respuesta."
        case .notFound: return "No se encontró el personaje."
        case .emptyResults: return "No hubo resultados para la búsqueda."
        }
    }
}
