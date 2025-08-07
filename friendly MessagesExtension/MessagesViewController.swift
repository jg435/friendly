//
//  MessagesViewController.swift
//  friendly MessagesExtension
//
//  Created by Jayesh on 8/6/25.
//

import UIKit
import Messages
// import EventKit  // Temporarily removed to isolate crash

class MessagesViewController: MSMessagesAppViewController {
    
    // private let calendarManager = CalendarManager()  // Temporarily disabled
    private var availableSlots: [AvailableTimeSlot] = []
    
    @IBOutlet weak var availabilityTableView: UITableView!
    @IBOutlet weak var statusLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        print("MessagesViewController viewDidLoad called")
        setupUI()
    }
    
    private func setupUI() {
        print("Setting up UI...")
        
        // Check outlet connections
        print("statusLabel connected: \(statusLabel != nil)")
        print("availabilityTableView connected: \(availabilityTableView != nil)")
        
        // Simple setup without adding programmatic UI elements
        statusLabel?.text = "Tap below to find meeting times"
        
        // Set delegates safely
        if let tableView = availabilityTableView {
            print("Setting table view delegates")
            tableView.delegate = self
            tableView.dataSource = self
        } else {
            print("ERROR: availabilityTableView is nil!")
        }
    }
    
    @IBAction func findMeetingTimesTapped(_ sender: UIButton) {
        print("Find meeting times button tapped - BASIC VERSION")
        
        // Ultra-simple version - no calendar access at all
        statusLabel?.text = "Button tapped successfully!"
        
        // Just create sample data without any calendar code
        createSampleAvailability()
    }
    
    // MARK: - Calendar Integration (All disabled to isolate crash)
    /*
    private func checkCalendarPermissionOnly() {
        // All calendar code temporarily disabled
    }
    
    private func requestCalendarPermissionSimple() {
        // All calendar code temporarily disabled  
    }
    */
    
    private func createSampleAvailability() {
        print("Creating sample availability data")
        
        let calendar = Calendar.current
        let now = Date()
        
        // Create sample time slots
        availableSlots = []
        
        for i in 1...3 {
            if let futureDate = calendar.date(byAdding: .day, value: i, to: now),
               let startTime = calendar.date(bySettingHour: 17, minute: 0, second: 0, of: futureDate),
               let endTime = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: futureDate) {
                
                let slot = AvailableTimeSlot(start: startTime, end: endTime, participants: [])
                availableSlots.append(slot)
            }
        }
        
        print("Created \(availableSlots.count) sample slots")
        updateAvailabilityDisplay()
    }
    
    // MARK: - Conversation Handling
    
    override func willBecomeActive(with conversation: MSConversation) {
        // Called when the extension is about to move from the inactive to active state.
        // This will happen when the extension is about to present UI.
        
        // Use this method to configure the extension and restore previously stored state.
    }
    
    override func didResignActive(with conversation: MSConversation) {
        // Called when the extension is about to move from the active to inactive state.
        // This will happen when the user dismisses the extension, changes to a different
        // conversation or quits Messages.
        
        // Use this method to release shared resources, save user data, invalidate timers,
        // and store enough state information to restore your extension to its current state
        // in case it is terminated later.
    }
   
    override func didReceive(_ message: MSMessage, conversation: MSConversation) {
        // Temporarily disabled bot functionality to isolate crash
        print("Received message: \(message.summaryText ?? "no text")")
    }
    
    // MARK: - Bot request handling (disabled for now)
    /*
    private func handleBotRequest(_ text: String, conversation: MSConversation) {
        // Disabled - references unavailable methods
    }
    */
    
    // MARK: - Message handling (disabled for now)
    /*
    private func findAvailableTimes(for request: SchedulingRequest, conversation: MSConversation) async {
        // Disabled - was causing calendarManager reference error
        createSampleAvailability()
    }
    */
    
    private func updateAvailabilityDisplay() {
        print("Updating availability display with \(availableSlots.count) slots")
        
        guard let tableView = availabilityTableView else {
            print("Error: availabilityTableView is nil")
            statusLabel?.text = "UI Error: Table view not connected"
            return
        }
        
        tableView.reloadData()
        
        if availableSlots.isEmpty {
            statusLabel?.text = "No available times found"
        } else {
            statusLabel?.text = "Found \(availableSlots.count) available time slots"
        }
    }
    
    private func sendAvailabilityResponse(conversation: MSConversation) {
        if availableSlots.isEmpty {
            sendBotResponse("I couldn't find any available times when everyone is free. Try checking for a different time period or specific days.", conversation: conversation)
            return
        }
        
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        
        var responseText = "Here are the available times:\n\n"
        for (index, slot) in availableSlots.prefix(5).enumerated() {
            responseText += "\(index + 1). \(formatter.string(from: slot.start)) - \(formatter.string(from: slot.end))\n"
        }
        
        if availableSlots.count > 5 {
            responseText += "\n... and \(availableSlots.count - 5) more slots"
        }
        
        sendBotResponse(responseText, conversation: conversation)
    }
    
    private func sendBotResponse(_ text: String, conversation: MSConversation) {
        let message = MSMessage()
        message.summaryText = text
        
        conversation.insert(message) { error in
            if let error = error {
                print("Error sending message: \(error)")
            }
        }
    }
    
    override func didStartSending(_ message: MSMessage, conversation: MSConversation) {
        // Called when the user taps the send button.
    }
    
    override func didCancelSending(_ message: MSMessage, conversation: MSConversation) {
        // Called when the user deletes the message without sending it.
    
        // Use this to clean up state related to the deleted message.
    }
    
    override func willTransition(to presentationStyle: MSMessagesAppPresentationStyle) {
        // Called before the extension transitions to a new presentation style.
    
        // Use this method to prepare for the change in presentation style.
    }
    
    override func didTransition(to presentationStyle: MSMessagesAppPresentationStyle) {
        // Called after the extension transitions to a new presentation style.
    
        // Use this method to finalize any behaviors associated with the change in presentation style.
    }

}

extension MessagesViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        print("Table view requesting number of rows: \(availableSlots.count)")
        return availableSlots.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        print("Creating cell for row \(indexPath.row)")
        
        guard indexPath.row < availableSlots.count else {
            print("Error: indexPath.row \(indexPath.row) >= availableSlots.count \(availableSlots.count)")
            return UITableViewCell()
        }
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "AvailabilityCell") ?? UITableViewCell(style: .subtitle, reuseIdentifier: "AvailabilityCell")
        
        let slot = availableSlots[indexPath.row]
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        
        cell.textLabel?.text = "Available: \(formatter.string(from: slot.start))"
        cell.detailTextLabel?.text = "Until \(formatter.string(from: slot.end))"
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        print("Selected row \(indexPath.row)")
        tableView.deselectRow(at: indexPath, animated: true)
    }
}
