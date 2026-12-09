import HydrationModel
import LocalizationImplement
import SwiftUI
import UtilsImplement
import WidgetKit

struct DrinkWaterWidgetEntryView: View {
    @Environment(\.widgetRenderingMode) private var renderingMode
    let entry: DrinkWaterEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            if entry.hasReadError {
                Text(L10n.tr("hydrationReadFailureTitle"))
                    .font(.headline)
                Text(L10n.tr("hydrationReadOpenAppTitle"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                HStack(spacing: 4) {
                    intakeSummary
                    waterLevel
                }

                Spacer(minLength: 0)
                HStack {
                    Spacer(minLength: 0)
                    if entry.isLimitReached {
                        Label(L10n.tr("insightWeeklyReportAchievedTitle"), systemImage: "checkmark")
                            .font(.caption.bold())
                    } else {
                        logButton
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .widgetURL(URL(string: "mulimi://hydration/record"))
    }

    private var intakeSummary: some View {
        let amount = Text(entry.intakeML, format: .number).font(.title.bold())
        let unit = Text(verbatim: "mL").font(.caption.bold())
        return VStack(alignment: .leading, spacing: 2) {
            Text(L10n.tr("widgetWaterToday"))
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text("\(amount) \(unit)")
                .accessibilityLabel(entry.intakeText)
            Text(L10n.tr("widgetGoalFormat", Int(entry.dailyLimit.rounded()).formatted()))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var waterLevel: some View {
        let symbol = Image(systemName: entry.mainIconSymbol).resizable().scaledToFit()
        return symbol
            .foregroundStyle(.secondary)
            .overlay {
                symbol
                    .symbolVariant(.fill)
                    .foregroundStyle(renderingMode == .fullColor ? Color.teal : Color.primary)
                    .mask {
                        Rectangle().scaleEffect(x: 1, y: entry.progressFraction, anchor: .bottom)
                    }
                    .widgetAccentable()
            }
            .frame(width: 36, height: 48)
            .accessibilityHidden(true)
    }

    private var logButton: some View {
        let glass = HydrationServing.defaultGlassVolumeML
        return Button(intent: LogWaterAppIntent()) {
            Text(verbatim: "+ \(glass.formatted()) mL")
                .font(.subheadline.bold())
                .foregroundStyle(.primary)
                .padding(.horizontal, 12)
                .frame(minWidth: 44, minHeight: 44)
                .background {
                    Capsule()
                        .fill(renderingMode == .fullColor ? Color.teal.opacity(0.35) : Color.primary.opacity(0.2))
                        .widgetAccentable()
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L10n.tr("widgetLogWaterFormat", glass))
    }
}

struct DrinkWaterWidget: Widget {
    let kind: String = .widgetKind

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: ConfigurationAppIntent.self,
            provider: DrinkWaterWidgetProvider()
        ) { entry in
            DrinkWaterWidgetEntryView(entry: entry)
                .containerBackground(Color(uiColor: .systemBackground), for: .widget)
        }
        .configurationDisplayName(Text(L10n.tr("widgetHomeName")))
        .description(Text(L10n.tr("widgetHomeDescription")))
        .supportedFamilies([.systemSmall])
    }
}

#Preview(as: .systemSmall) {
    DrinkWaterWidget()
} timeline: {
    DrinkWaterEntry.example
    DrinkWaterEntry(date: .now, currentIntakeML: 0, dailyLimit: 2_000, mainIconSymbol: "drop")
    DrinkWaterEntry(date: .now, currentIntakeML: 2_000, dailyLimit: 2_000, mainIconSymbol: "drop")
    DrinkWaterEntry(date: .now, currentIntakeML: 2_250, dailyLimit: 2_000, mainIconSymbol: "drop")
    DrinkWaterEntry.unavailable(date: .now)
}
