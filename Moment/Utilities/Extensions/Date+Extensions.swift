import Foundation

extension Date {
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    var endOfDay: Date {
        var components = DateComponents()
        components.day = 1
        components.second = -1
        return Calendar.current.date(byAdding: components, to: startOfDay) ?? self
    }

    var startOfWeek: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: self)
        return calendar.date(from: components) ?? self
    }

    var startOfMonth: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: self)
        return calendar.date(from: components) ?? self
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    var isYesterday: Bool {
        Calendar.current.isDateInYesterday(self)
    }

    var isThisWeek: Bool {
        Calendar.current.isDate(self, equalTo: Date(), toGranularity: .weekOfYear)
    }

    var isThisMonth: Bool {
        Calendar.current.isDate(self, equalTo: Date(), toGranularity: .month)
    }

    func formatted(as style: DateFormattingStyle) -> String {
        let formatter = DateFormatter()

        switch style {
        case .time:
            formatter.timeStyle = .short
        case .date:
            formatter.dateStyle = .medium
        case .dateAndTime:
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
        case .relative:
            if isToday {
                return "Today"
            } else if isYesterday {
                return "Yesterday"
            } else {
                formatter.dateStyle = .medium
            }
        }

        return formatter.string(from: self)
    }

    enum DateFormattingStyle {
        case time
        case date
        case dateAndTime
        case relative
    }

    func adding(_ component: Calendar.Component, value: Int) -> Date {
        Calendar.current.date(byAdding: component, value: value, to: self) ?? self
    }

    var dayOfWeek: Int {
        Calendar.current.component(.weekday, from: self)
    }

    var hourOfDay: Int {
        Calendar.current.component(.hour, from: self)
    }
}
