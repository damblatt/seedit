import Foundation
import SwiftData

@Model
final class InterestTier {
    var lowerBound: Int
    var upperBound: Int?
    var rate: Double
    var order: Int

    init(lowerBound: Int, upperBound: Int? = nil, rate: Double, order: Int) {
        self.lowerBound = lowerBound
        self.upperBound = upperBound
        self.rate = rate
        self.order = order
    }
}
