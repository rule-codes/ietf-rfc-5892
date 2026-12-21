internal import Unicode_UCD

extension IETF.RFC.`5892` {

    @frozen public enum Rule: Sendable, Hashable, CaseIterable {

        case zeroWidthNonJoiner

        case zeroWidthJoiner

        case middleDot

        case greekLowerNumeralSign

        case hebrewGeresh

        case hebrewGershayim

        case katakanaMiddleDot

        case arabicIndicDigits

        case extendedArabicIndicDigits
    }
}

extension IETF.RFC.`5892`.Rule {

    public init?(_ scalar: Unicode.Scalar) {
        switch scalar.value {
        case 0x200C: self = .zeroWidthNonJoiner
        case 0x200D: self = .zeroWidthJoiner
        case 0x00B7: self = .middleDot
        case 0x0375: self = .greekLowerNumeralSign
        case 0x05F3: self = .hebrewGeresh
        case 0x05F4: self = .hebrewGershayim
        case 0x30FB: self = .katakanaMiddleDot
        case 0x0660...0x0669: self = .arabicIndicDigits
        case 0x06F0...0x06F9: self = .extendedArabicIndicDigits
        default: return nil
        }
    }
}

extension IETF.RFC.`5892`.Rule {

    public func allows(at index: Array<Unicode.Scalar>.Index, in scalars: [Unicode.Scalar]) -> Bool {
        let before = index > scalars.startIndex ? scalars[index - 1] : nil
        let after = index + 1 < scalars.endIndex ? scalars[index + 1] : nil
        switch self {
        case .zeroWidthNonJoiner:
            return Self.virama(before) || Self.joins(at: index, in: scalars)

        case .zeroWidthJoiner:
            return Self.virama(before)

        case .middleDot:
            return before == "l" && after == "l"

        case .greekLowerNumeralSign:
            return after.map { ISO.`15924`.Alpha4(script: $0) == .Grek } ?? false

        case .hebrewGeresh, .hebrewGershayim:
            return before.map { ISO.`15924`.Alpha4(script: $0) == .Hebr } ?? false

        case .katakanaMiddleDot:
            return scalars.contains { [.Hira, .Kana, .Hani].contains(ISO.`15924`.Alpha4(script: $0)) }

        case .arabicIndicDigits:
            return !scalars.contains { (0x06F0...0x06F9).contains($0.value) }

        case .extendedArabicIndicDigits:
            return !scalars.contains { (0x0660...0x0669).contains($0.value) }
        }
    }
}

extension IETF.RFC.`5892`.Rule {

    static func virama(_ scalar: Unicode.Scalar?) -> Bool {
        scalar?.properties.canonicalCombiningClass == .virama
    }

    static func joins(at index: Int, in scalars: [Unicode.Scalar]) -> Bool {
        let left = scalars[..<index].reversed().first { Unicode.UCD.Joining($0) != .transparent }
        let right = scalars[(index + 1)...].first { Unicode.UCD.Joining($0) != .transparent }
        guard let left, let right else { return false }
        return [.leftJoining, .dualJoining].contains(Unicode.UCD.Joining(left))
            && [.rightJoining, .dualJoining].contains(Unicode.UCD.Joining(right))
    }
}
