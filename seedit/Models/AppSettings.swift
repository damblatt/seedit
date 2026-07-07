import Foundation
import SwiftData

@Model
final class AppSettings {
    var interestRate: Double = 0
    var payoutDate: Date? = nil
    var useTieredInterest: Bool = false

    var themeRaw: String = AppTheme.system.rawValue
    var accentColorRaw: String = AccentColorOption.sage.rawValue
    var interestModeRaw: String = InterestMode.targetPot.rawValue

    @Relationship(deleteRule: .nullify)
    var interestTargetPot: Pot? = nil

    @Relationship(deleteRule: .cascade)
    var interestTiers: [InterestTier] = []

    init(
        interestRate: Double = 0,
        payoutDate: Date? = nil,
        theme: AppTheme = .system,
        accentColor: AccentColorOption = .sage,
        interestMode: InterestMode = .targetPot,
        useTieredInterest: Bool = false
    ) {
        self.interestRate = interestRate
        self.payoutDate = payoutDate
        self.themeRaw = theme.rawValue
        self.accentColorRaw = accentColor.rawValue
        self.interestModeRaw = interestMode.rawValue
        self.useTieredInterest = useTieredInterest
    }

    var theme: AppTheme {
        get { AppTheme(rawValue: themeRaw) ?? .system }
        set { themeRaw = newValue.rawValue }
    }

    var accentColor: AccentColorOption {
        get { AccentColorOption(rawValue: accentColorRaw) ?? .sage }
        set { accentColorRaw = newValue.rawValue }
    }

    var interestMode: InterestMode {
        get { InterestMode(rawValue: interestModeRaw) ?? .targetPot }
        set { interestModeRaw = newValue.rawValue }
    }

    var sortedInterestTiers: [InterestTier] {
        interestTiers.sorted { $0.order < $1.order }
    }
}
