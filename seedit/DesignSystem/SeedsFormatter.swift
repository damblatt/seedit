import Foundation

enum SeedsFormatter {
    static func number(_ amount: Int) -> String {
        amount.formatted(.number.grouping(.automatic))
    }

    static func signedNumber(_ amount: Int) -> String {
        let sign = amount >= 0 ? "+ " : "− "
        return sign + number(abs(amount))
    }
}
