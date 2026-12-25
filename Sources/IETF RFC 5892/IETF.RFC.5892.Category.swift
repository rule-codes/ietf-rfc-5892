internal import Unicode_Normalization
internal import Unicode_UCD

extension IETF.RFC.`5892` {

    @frozen public enum Category: Hashable, CaseIterable {

        case letterDigits

        case unstable

        case ignorableProperties

        case ignorableBlocks

        case ldh

        case exceptions

        case backwardCompatible

        case joinControl

        case oldHangulJamo

        case unassigned
    }
}

extension IETF.RFC.`5892`.Category {

    public func contains(_ scalar: Unicode.Scalar) -> Bool {
        let properties = scalar.properties
        switch self {
        case .letterDigits:
            switch properties.generalCategory {
            case .lowercaseLetter, .uppercaseLetter, .otherLetter, .decimalNumber, .modifierLetter,
                .nonspacingMark, .spacingMark:
                return true

            default:
                return false
            }

        case .unstable:
            return properties.changesWhenCaseFolded
                || Unicode.Normalization.Form.kc.normalize([scalar]) != [scalar]

        case .ignorableProperties:
            return properties.isDefaultIgnorableCodePoint || properties.isWhitespace
                || properties.isNoncharacterCodePoint

        case .ignorableBlocks:
            switch scalar.value {
            case 0x20D0...0x20FF, 0x1D100...0x1D1FF, 0x1D200...0x1D24F:
                return true

            default:
                return false
            }

        case .ldh:
            switch scalar.value {
            case 0x002D, 0x0030...0x0039, 0x0061...0x007A:
                return true

            default:
                return false
            }

        case .exceptions:
            return IETF.RFC.`5892`.Value(exception: scalar) != nil

        case .backwardCompatible:
            return false

        case .joinControl:
            return properties.isJoinControl

        case .oldHangulJamo:
            switch Unicode.UCD.Hangul(scalar) {
            case .leading, .vowel, .trailing:
                return true

            case .notApplicable, .leadingVowel, .leadingVowelTrailing:
                return false
            }

        case .unassigned:
            return properties.generalCategory == .unassigned && !properties.isNoncharacterCodePoint
        }
    }
}
