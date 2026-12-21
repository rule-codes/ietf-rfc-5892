extension IETF.RFC.`5892` {

    @frozen public enum Value: Sendable, Hashable, CaseIterable {

        case pvalid

        case contextj

        case contexto

        case disallowed

        case unassigned
    }
}

extension IETF.RFC.`5892`.Value {

    public init?(exception scalar: Unicode.Scalar) {
        switch scalar.value {
        case 0x00DF, 0x03C2, 0x06FD, 0x06FE, 0x0F0B, 0x3007:
            self = .pvalid

        case 0x00B7, 0x0375, 0x05F3, 0x05F4, 0x30FB, 0x0660...0x0669, 0x06F0...0x06F9:
            self = .contexto

        case 0x0640, 0x07FA, 0x302E, 0x302F, 0x3031...0x3035, 0x303B:
            self = .disallowed

        default:
            return nil
        }
    }
}
