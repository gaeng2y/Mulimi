import Foundation

public enum RoutineScheduleFormat {
    public static func weekday(_ value: Int) -> String {
        let keys = ["commonWeekdaySundayShort", "commonWeekdayMondayShort", "commonWeekdayTuesdayShort",
                    "commonWeekdayWednesdayShort", "commonWeekdayThursdayShort", "commonWeekdayFridayShort",
                    "commonWeekdaySaturdayShort"]
        guard (1...keys.count).contains(value) else { return "" }
        return L10n.tr(keys[value - 1])
    }

    public static func weekdays(_ values: [Int]) -> String {
        values.count == 7 ? L10n.tr("profileRoutineRepeatEverydayValue") : values.map(weekday).joined(separator: ", ")
    }

    public static func time(hour: Int, minute: Int) -> String {
        var calendar = Calendar.current
        calendar.locale = .current
        let date = calendar.date(from: DateComponents(hour: hour, minute: minute)) ?? .now
        return DateFormatter.localizedString(from: date, dateStyle: .none, timeStyle: .short)
    }
}
