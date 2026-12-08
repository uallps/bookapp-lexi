#if Edicion
import Foundation

/// O9 (Datos de edición): comprobación del ISBN, con su dígito de control. Es Swift puro, sin vistas ni ficheros.
enum ISBN {
    /// Acepta ISBN-10 e ISBN-13, con o sin guiones y espacios.
    static func isValid(_ text: String) -> Bool {
        let characters = Array(text.uppercased().filter { $0 != "-" && !$0.isWhitespace })
        switch characters.count {
        case 10: return isValid10(characters)
        case 13: return isValid13(characters)
        default: return false
        }
    }

    /// Los dígitos se multiplican por 10, 9, …, 1 y la suma es múltiplo de 11. El último puede ser X (10).
    private static func isValid10(_ characters: [Character]) -> Bool {
        var sum = 0
        for (index, character) in characters.enumerated() {
            let value = index == 9 && character == "X" ? 10 : digit(character)
            guard let value else { return false }
            sum += value * (10 - index)
        }
        return sum % 11 == 0
    }

    /// Empieza por 978 o 979; los dígitos se multiplican por 1, 3, 1, 3… y la suma es múltiplo de 10.
    private static func isValid13(_ characters: [Character]) -> Bool {
        guard ["978", "979"].contains(String(characters.prefix(3))) else { return false }
        var sum = 0
        for (index, character) in characters.enumerated() {
            guard let value = digit(character) else { return false }
            sum += value * (index.isMultiple(of: 2) ? 1 : 3)
        }
        return sum % 10 == 0
    }

    private static func digit(_ character: Character) -> Int? {
        character.isASCII ? character.wholeNumberValue : nil
    }
}
#endif
