import Foundation

class BotMessageParser {
    
    static func shouldRespondToMessage(_ text: String) -> Bool {
        let lowercaseText = text.lowercased()
        return lowercaseText.contains("@friendly") || lowercaseText.hasPrefix("friendly")
    }
    
    static func parseSchedulingRequest(_ text: String) -> SchedulingRequest? {
        let lowercaseText = text.lowercased()
        
        var requestType: SchedulingRequestType = .findTime
        var duration: TimeInterval = 3600 // Default 1 hour
        var preferredDays: [String] = []
        
        if lowercaseText.contains("meeting") || lowercaseText.contains("meet") {
            requestType = .meeting
        } else if lowercaseText.contains("call") {
            requestType = .call
        } else if lowercaseText.contains("hangout") || lowercaseText.contains("hang out") {
            requestType = .hangout
        }
        
        // Extract duration if mentioned
        let durationPatterns = [
            ("30 min", 1800.0),
            ("1 hour", 3600.0),
            ("2 hour", 7200.0),
            ("hour", 3600.0)
        ]
        
        for (pattern, seconds) in durationPatterns {
            if lowercaseText.contains(pattern) {
                duration = seconds
                break
            }
        }
        
        // Extract day preferences
        let dayPatterns = ["today", "tomorrow", "this week", "next week", "weekend"]
        for day in dayPatterns {
            if lowercaseText.contains(day) {
                preferredDays.append(day)
            }
        }
        
        return SchedulingRequest(
            type: requestType,
            duration: duration,
            preferredDays: preferredDays,
            originalMessage: text
        )
    }
}

enum SchedulingRequestType {
    case findTime
    case meeting
    case call
    case hangout
}

struct SchedulingRequest {
    let type: SchedulingRequestType
    let duration: TimeInterval
    let preferredDays: [String]
    let originalMessage: String
}