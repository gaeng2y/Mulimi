import AccountInterface
import DependencyInjectionImplement
import Foundation
import HydrationInterface
import OSLog
import WidgetKit

struct DrinkWaterWidgetProvider: AppIntentTimelineProvider {
    private let waterUseCase: DrinkWaterUseCase
    private let userPreferencesUseCase: UserPreferencesUseCase

    init() {
        self.waterUseCase = DIContainer.shared.resolve(DrinkWaterUseCase.self)
        self.userPreferencesUseCase = DIContainer.shared.resolve(UserPreferencesUseCase.self)
    }

    func placeholder(in context: Context) -> DrinkWaterEntry {
        .example
    }

    func snapshot(
        for configuration: ConfigurationAppIntent,
        in context: Context
    ) async -> DrinkWaterEntry {
        if context.isPreview { return .example }
        return await makeEntry(date: .now)
    }

    func timeline(
        for configuration: ConfigurationAppIntent,
        in context: Context
    ) async -> Timeline<DrinkWaterEntry> {
        let currentDate = Date()
        let entry = await makeEntry(date: currentDate)
        let family = String(describing: context.family)
        Logger(subsystem: "gaeng2y.DrinkWater", category: "WidgetTimeline")
            .info("family=\(family, privacy: .public) available=\(!entry.hasReadError, privacy: .public)")
        let nextDay = Calendar.current.dateInterval(of: .day, for: currentDate)?.end
            ?? currentDate.addingTimeInterval(15 * 60)
        // Never carry today's total into tomorrow while WidgetKit delays a reload.
        let expiredEntry = DrinkWaterEntry.unavailable(date: nextDay)
        return Timeline(
            entries: [entry, expiredEntry],
            policy: .after(min(currentDate.addingTimeInterval(15 * 60), nextDay))
        )
    }

    private func makeEntry(date: Date) async -> DrinkWaterEntry {
        let dailyLimit = userPreferencesUseCase.getDailyWaterLimit()
        let mainIconSymbol = userPreferencesUseCase.getMainIcon().systemImage

        do {
            let intake = try await waterUseCase.currentWaterIntakeML
            guard Calendar.current.isDate(date, inSameDayAs: .now) else { return .unavailable(date: date) }
            return DrinkWaterEntry(
                date: date,
                currentIntakeML: intake,
                dailyLimit: dailyLimit,
                mainIconSymbol: mainIconSymbol
            )
        } catch {
            return .unavailable(date: date)
        }
    }
}

struct DrinkWaterEntry: TimelineEntry {
    let date: Date
    let currentIntakeML: Double
    let dailyLimit: Double
    let mainIconSymbol: String
    var hasReadError = false
}

extension DrinkWaterEntry {
    static var example: Self {
        .init(date: .now, currentIntakeML: 1_250, dailyLimit: 2_000, mainIconSymbol: "drop")
    }

    static func unavailable(date: Date) -> Self {
        .init(
            date: date,
            currentIntakeML: 0,
            dailyLimit: 0,
            mainIconSymbol: "exclamationmark.triangle",
            hasReadError: true
        )
    }

    var intakeML: Int {
        Int(currentIntakeML.rounded())
    }

    var intakeText: String {
        "\(intakeML.formatted()) mL"
    }

    var progressFraction: Double {
        guard dailyLimit > 0 else { return 0 }
        return min(max(currentIntakeML / dailyLimit, 0), 1)
    }

    var progressText: String {
        progressFraction.formatted(.percent.precision(.fractionLength(0)).rounded(rule: .down))
    }

    var isLimitReached: Bool {
        currentIntakeML >= dailyLimit
    }
}
