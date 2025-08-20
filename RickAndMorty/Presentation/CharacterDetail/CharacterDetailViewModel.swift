import Foundation

struct CharacterDetailViewData {
    let name: String
    let ageText: String
    let speciesText: String
    let imageURL: URL?
}

/// **SRP**: solo adapta el modelo para la UI (formateo).
@MainActor
final class CharacterDetailViewModel {
    private let character: CharacterDTO
    init(character: CharacterDTO) { self.character = character }

    var viewData: CharacterDetailViewData {
        let isMorty = character.id == 2 ||
            character.name.caseInsensitiveCompare("Morty Smith") == .orderedSame ||
            character.name.caseInsensitiveCompare("Morty") == .orderedSame
        let age = isMorty ? "14" : "N/A"

        return CharacterDetailViewData(
            name: character.name,
            ageText: "Age: \(age)",
            speciesText: "Species: \(character.species)",
            imageURL: URL(string: character.image)
        )
    }
}
