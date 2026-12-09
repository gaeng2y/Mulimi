import LocalizationImplement
import SwiftUI
import WidgetKit

struct DrinkWaterLockScreenWidgetEntryView: View {
    @Environment(\.widgetFamily) private var widgetFamily
    let entry: DrinkWaterEntry

    var body: some View {
        Group {
            if entry.hasReadError {
                if widgetFamily == .accessoryCircular {
                    Image(systemName: "exclamationmark.triangle")
                        .accessibilityLabel(L10n.tr("hydrationReadOpenAppDescription"))
                } else {
                    Label(L10n.tr("hydrationReadOpenAppTitle"), systemImage: "exclamationmark.triangle")
                }
            } else {
                hydrationContent
            }
        }
        .widgetURL(URL(string: "mulimi://hydration/record"))
    }

    @ViewBuilder
    private var hydrationContent: some View {
        switch widgetFamily {
        case .accessoryInline:
            Label(entry.intakeText, systemImage: entry.mainIconSymbol)
                .symbolVariant(.fill)
                .accessibilityLabel(L10n.tr("widgetIntakeFormat", entry.intakeText))
        case .accessoryCircular:
            Gauge(value: entry.progressFraction) {
                Image(systemName: "drop.fill")
            } currentValueLabel: {
                VStack(spacing: 0) {
                    Image(systemName: "drop.fill")
                        .font(.caption2)
                    Text(entry.progressText)
                        .font(.caption.bold())
                }
            }
            .gaugeStyle(.accessoryCircularCapacity)
            .accessibilityLabel(L10n.tr("widgetGoalProgress"))
            .accessibilityValue(entry.progressText)
        default:
            VStack(alignment: .leading, spacing: 1) {
                Text(L10n.tr("widgetWaterToday"))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(entry.intakeText)
                    .font(.title2.bold())
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .accessibilityElement(children: .combine)
        }
    }
}

struct DrinkWaterLockScreenWidget: Widget {
    private let kind = "MulimeeLockScreenWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: ConfigurationAppIntent.self,
            provider: DrinkWaterWidgetProvider()
        ) { entry in
            DrinkWaterLockScreenWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName(Text(L10n.tr("widgetLockName")))
        .description(Text(L10n.tr("widgetLockDescription")))
        .supportedFamilies([.accessoryInline, .accessoryCircular, .accessoryRectangular])
    }
}

#Preview(as: .accessoryRectangular) {
    DrinkWaterLockScreenWidget()
} timeline: {
    DrinkWaterEntry.example
}

#Preview(as: .accessoryCircular) {
    DrinkWaterLockScreenWidget()
} timeline: {
    DrinkWaterEntry.example
}

#Preview(as: .accessoryInline) {
    DrinkWaterLockScreenWidget()
} timeline: {
    DrinkWaterEntry(date: .now, currentIntakeML: 1_250, dailyLimit: 2_000, mainIconSymbol: "heart")
}
