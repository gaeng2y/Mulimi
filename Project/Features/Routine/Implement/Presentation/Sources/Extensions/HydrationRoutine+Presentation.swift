import LocalizationImplement
import RoutineModel

public extension RoutineWeekday {
    var shortDisplayName: String {
        RoutineScheduleFormat.weekday(rawValue)
    }
}

public extension HydrationRoutine {
    var timeText: String {
        RoutineScheduleFormat.time(hour: hour, minute: minute)
    }

    var weekdayText: String {
        RoutineScheduleFormat.weekdays(weekdays.map(\.rawValue))
    }
}
