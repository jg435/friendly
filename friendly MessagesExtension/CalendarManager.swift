import EventKit
import Foundation

class CalendarManager {
    private let eventStore = EKEventStore()
    
    func requestCalendarAccess() async -> Bool {
        return await withCheckedContinuation { continuation in
            eventStore.requestAccess(to: .event) { granted, error in
                if let error = error {
                    print("Calendar access error: \(error)")
                }
                continuation.resume(returning: granted)
            }
        }
    }
    
    func getAvailability(for participants: [String], startDate: Date, endDate: Date) async -> [AvailableTimeSlot] {
        guard await requestCalendarAccess() else { return [] }
        
        let calendars = eventStore.calendars(for: .event)
        let predicate = eventStore.predicateForEvents(withStart: startDate, end: endDate, calendars: calendars)
        let events = eventStore.events(matching: predicate)
        
        return findAvailableSlots(events: events, startDate: startDate, endDate: endDate)
    }
    
    private func findAvailableSlots(events: [EKEvent], startDate: Date, endDate: Date) -> [AvailableTimeSlot] {
        var availableSlots: [AvailableTimeSlot] = []
        let calendar = Calendar.current
        
        var currentDate = startDate
        while currentDate < endDate {
            let dayStart = calendar.startOfDay(for: currentDate)
            let nextDay = calendar.date(byAdding: .day, value: 1, to: dayStart)!
            
            let isWeekend = calendar.isDateInWeekend(currentDate)
            let availableStart: Date
            let availableEnd: Date
            
            if isWeekend {
                availableStart = dayStart
                availableEnd = calendar.date(bySettingHour: 23, minute: 59, second: 59, of: dayStart)!
            } else {
                availableStart = calendar.date(bySettingHour: 17, minute: 0, second: 0, of: dayStart)!
                availableEnd = calendar.date(bySettingHour: 23, minute: 59, second: 59, of: dayStart)!
            }
            
            let dayEvents = events.filter { event in
                return event.startDate < availableEnd && event.endDate > availableStart
            }
            
            if dayEvents.isEmpty {
                let slot = AvailableTimeSlot(start: availableStart, end: availableEnd, participants: [])
                availableSlots.append(slot)
            }
            
            currentDate = nextDay
        }
        
        return availableSlots
    }
}

struct AvailableTimeSlot {
    let start: Date
    let end: Date
    let participants: [String]
}