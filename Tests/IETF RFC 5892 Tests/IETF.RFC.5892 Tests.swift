import IETF_RFC_5892
import Testing

enum `IETF.RFC.5892 Tests` {}

extension `IETF.RFC.5892 Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `IETF.RFC.5892 Tests`.Test {

    static func allows(_ text: String, at index: Int) -> Bool {
        let scalars = Self.scalars(text)
        guard let rule = IETF.RFC.`5892`.Rule(scalars[index]) else { return false }
        return rule.allows(at: index, in: scalars)
    }
}

extension `IETF.RFC.5892 Tests`.Test {

    static func scalars(_ text: String) -> [Unicode.Scalar] {
        Array(text.unicodeScalars)
    }
}

extension `IETF.RFC.5892 Tests`.Test.Unit {

    typealias Test = `IETF.RFC.5892 Tests`.Test

    @Test
    func `the exceptions of section 2.6 have their values`() {
        #expect(IETF.RFC.`5892`.Value(exception: "\u{00DF}") == .pvalid)
        #expect(IETF.RFC.`5892`.Value(exception: "\u{00B7}") == .contexto)
        #expect(IETF.RFC.`5892`.Value(exception: "\u{0665}") == .contexto)
        #expect(IETF.RFC.`5892`.Value(exception: "\u{3033}") == .disallowed)
        #expect(IETF.RFC.`5892`.Value(exception: "a") == nil)
    }

    @Test
    func `a code point is in the categories of section 2 that hold it`() {
        #expect(IETF.RFC.`5892`.Category.letterDigits.contains("\u{03C0}"))
        #expect(!IETF.RFC.`5892`.Category.letterDigits.contains("\u{2666}"))
        #expect(IETF.RFC.`5892`.Category.ignorableProperties.contains("\u{00AD}"))
        #expect(IETF.RFC.`5892`.Category.ignorableProperties.contains(" "))
        #expect(IETF.RFC.`5892`.Category.ignorableProperties.contains("\u{FFFF}"))
        #expect(IETF.RFC.`5892`.Category.ignorableBlocks.contains("\u{1D100}"))
        #expect(IETF.RFC.`5892`.Category.ldh.contains("-"))
        #expect(!IETF.RFC.`5892`.Category.ldh.contains("A"))
        #expect(IETF.RFC.`5892`.Category.joinControl.contains("\u{200D}"))
        #expect(IETF.RFC.`5892`.Category.oldHangulJamo.contains("\u{1100}"))
        #expect(!IETF.RFC.`5892`.Category.oldHangulJamo.contains("\u{AC00}"))
        #expect(IETF.RFC.`5892`.Category.unassigned.contains("\u{0378}"))
        #expect(!IETF.RFC.`5892`.Category.unassigned.contains("\u{FFFF}"))
    }

    @Test(arguments: ["A", "\u{03A9}", "\u{00DF}", "\u{03C2}"] as [Unicode.Scalar])
    func `a code point that case folding changes is Unstable`(_ scalar: Unicode.Scalar) {
        #expect(IETF.RFC.`5892`.Category.unstable.contains(scalar))
    }

    @Test(arguments: ["\u{00AA}", "\u{00B5}", "\u{0132}", "\u{FF41}", "\u{2126}"] as [Unicode.Scalar])
    func `a code point that NFKC changes is Unstable`(_ scalar: Unicode.Scalar) {
        #expect(IETF.RFC.`5892`.Category.unstable.contains(scalar))
    }

    @Test(arguments: ["a", "-", "\u{03C0}", "\u{4E00}", "\u{0378}"] as [Unicode.Scalar])
    func `a code point that NFKC and case folding leave is not Unstable`(_ scalar: Unicode.Scalar) {
        #expect(!IETF.RFC.`5892`.Category.unstable.contains(scalar))
    }

    @Test
    func `the contextual rules of appendix A allow their contexts`() {
        #expect(Test.allows("\u{0915}\u{094D}\u{200C}", at: 2))
        #expect(Test.allows("\u{0628}\u{200C}\u{0627}", at: 1))
        #expect(Test.allows("\u{0628}\u{064B}\u{200C}\u{064B}\u{0627}", at: 2))
        #expect(Test.allows("\u{0915}\u{094D}\u{200D}", at: 2))
        #expect(Test.allows("l\u{00B7}l", at: 1))
        #expect(Test.allows("\u{0375}\u{03B1}", at: 0))
        #expect(Test.allows("\u{05D0}\u{05F3}", at: 1))
        #expect(Test.allows("\u{30A2}\u{30FB}", at: 1))
        #expect(Test.allows("\u{0661}\u{0662}", at: 0))
    }
}

extension `IETF.RFC.5892 Tests`.Test.`Edge Case` {

    typealias Test = `IETF.RFC.5892 Tests`.Test

    @Test(arguments: ["\u{0390}", "\u{01F0}"] as [Unicode.Scalar])
    func `a code point that NFKC composes again after case folding is not Unstable`(_ scalar: Unicode.Scalar) {
        #expect(!IETF.RFC.`5892`.Category.unstable.contains(scalar))
    }

    @Test
    func `the contextual rules of appendix A refuse other contexts`() {
        #expect(!Test.allows("a\u{200C}b", at: 1))
        #expect(!Test.allows("\u{200C}", at: 0))
        #expect(!Test.allows("\u{0627}\u{200C}\u{0628}", at: 1))
        #expect(!Test.allows("a\u{200D}", at: 1))
        #expect(!Test.allows("a\u{00B7}l", at: 1))
        #expect(!Test.allows("\u{0375}a", at: 0))
        #expect(!Test.allows("\u{0375}", at: 0))
        #expect(!Test.allows("a\u{05F4}", at: 1))
        #expect(!Test.allows("\u{05F3}", at: 0))
        #expect(!Test.allows("a\u{30FB}", at: 1))
        #expect(!Test.allows("\u{0661}\u{06F2}", at: 0))
        #expect(!Test.allows("\u{06F1}\u{0662}", at: 0))
    }
}
