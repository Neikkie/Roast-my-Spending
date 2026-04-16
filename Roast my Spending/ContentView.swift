//
//  ContentView.swift
//  Roast my Spending
//
//  Created by Shanique Beckford on 4/16/26.
//

import SwiftUI

struct SpendingCategory: Identifiable, Equatable {
    let id = UUID()
    var name: String
    var amount: Double
    var emoji: String
    
    static func == (lhs: SpendingCategory, rhs: SpendingCategory) -> Bool {
        lhs.id == rhs.id && lhs.name == rhs.name && lhs.amount == rhs.amount
    }
}

struct RoastHistory: Identifiable, Codable {
    let id: UUID
    let date: Date
    let totalSpent: Double
    let categories: [String: Double]
    let roastText: String
    
    init(id: UUID = UUID(), date: Date = Date(), totalSpent: Double, categories: [String: Double], roastText: String) {
        self.id = id
        self.date = date
        self.totalSpent = totalSpent
        self.categories = categories
        self.roastText = roastText
    }
}

enum RoastIntensity: String, CaseIterable {
    case mild = "Mild (Go easy on me)"
    case medium = "Medium (Standard roast)"
    case savage = "Savage (Destroy me)"
}

enum ChatState: Equatable {
    case welcome
    case askingCategory
    case askingAmount(category: SpendingCategory)
    case addingMore
    case finalRoast
    
    static func == (lhs: ChatState, rhs: ChatState) -> Bool {
        switch (lhs, rhs) {
        case (.welcome, .welcome),
             (.askingCategory, .askingCategory),
             (.askingAmount, .askingAmount),
             (.addingMore, .addingMore),
             (.finalRoast, .finalRoast):
            return true
        default:
            return false
        }
    }
}

struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isBot: Bool
    let timestamp = Date()
}

struct Achievement: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let emoji: String
    let dateEarned: Date
    
    init(id: UUID = UUID(), title: String, description: String, emoji: String, dateEarned: Date = Date()) {
        self.id = id
        self.title = title
        self.description = description
        self.emoji = emoji
        self.dateEarned = dateEarned
    }
}

struct ContentView: View {
    let availableCategories: [SpendingCategory] = [
        SpendingCategory(name: "Food & Dining", amount: 0, emoji: "🍔"),
        SpendingCategory(name: "Coffee", amount: 0, emoji: "☕️"),
        SpendingCategory(name: "Shopping", amount: 0, emoji: "🛍️"),
        SpendingCategory(name: "Entertainment", amount: 0, emoji: "🎬"),
        SpendingCategory(name: "Transport", amount: 0, emoji: "🚗"),
        SpendingCategory(name: "Groceries", amount: 0, emoji: "🛒"),
        SpendingCategory(name: "Subscriptions", amount: 0, emoji: "📱"),
        SpendingCategory(name: "Alcohol & Bars", amount: 0, emoji: "🍺"),
        SpendingCategory(name: "Fitness & Health", amount: 0, emoji: "💪"),
        SpendingCategory(name: "Beauty & Personal Care", amount: 0, emoji: "💄"),
        SpendingCategory(name: "Gaming", amount: 0, emoji: "🎮"),
        SpendingCategory(name: "Books & Education", amount: 0, emoji: "📚"),
        SpendingCategory(name: "Pet Care", amount: 0, emoji: "🐕"),
        SpendingCategory(name: "Travel", amount: 0, emoji: "✈️"),
        SpendingCategory(name: "Gifts", amount: 0, emoji: "🎁")
    ]
    
    @State private var messages: [ChatMessage] = []
    @State private var chatState: ChatState = .welcome
    @State private var userSpending: [SpendingCategory] = []
    @State private var isTyping: Bool = false
    @State private var amountInput: String = ""
    @State private var currentCategory: SpendingCategory?
    @State private var showSettings: Bool = false
    @State private var showHistory: Bool = false
    @State private var roastIntensity: RoastIntensity = .medium
    @State private var history: [RoastHistory] = []
    @State private var userName: String = ""
    @State private var showWeeklyGoal: Bool = false
    @State private var weeklyGoal: Double = 0
    @State private var showComparison: Bool = false
    @State private var showAchievements: Bool = false
    @State private var achievements: [Achievement] = []
    @State private var showOnboarding: Bool = false
    @State private var hasCompletedOnboarding: Bool = true
    @State private var userBirthday: Date?
    @State private var showBirthdayMessage: Bool = false
    @State private var isFirstBirthday: Bool = false
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color.black, Color.gray.opacity(0.9)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            if showOnboarding {
                OnboardingView(onComplete: {
                    hasCompletedOnboarding = true
                    UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
                    withAnimation {
                        showOnboarding = false
                    }
                })
                .transition(.opacity)
            } else if chatState == .finalRoast {
                // Shareable roast card
                RoastCardView(
                    userSpending: userSpending,
                    roastText: messages.last?.text ?? "",
                    onTryAgain: resetChat
                )
                .transition(.scale.combined(with: .opacity))
            } else {
                // Simple input flow
                VStack(spacing: 0) {
                    // Header with menu buttons
                    VStack(spacing: 0) {
                        HStack {
                            Button(action: {
                                showHistory = true
                            }) {
                                Image(systemName: "clock.arrow.circlepath")
                                    .font(.title2)
                                    .foregroundColor(.white)
                            }
                            
                            Spacer()
                            
                            VStack(spacing: 4) {
                                Text("💸")
                                    .font(.system(size: 50))
                                
                                Text("Roast My Spending")
                                    .font(.system(size: 24, weight: .black, design: .rounded))
                                    .foregroundColor(.white)
                            }
                            
                            Spacer()
                            
                            Button(action: {
                                showSettings = true
                            }) {
                                Image(systemName: "gearshape.fill")
                                    .font(.title2)
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        
                        // Quick action buttons
                        HStack(spacing: 12) {
                            Button(action: {
                                showWeeklyGoal = true
                            }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "target")
                                        .font(.caption)
                                    Text(weeklyGoal > 0 ? "$\(Int(weeklyGoal)) Goal" : "Set Goal")
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.orange.opacity(0.2))
                                .foregroundColor(.orange)
                                .cornerRadius(20)
                            }
                            
                            if !achievements.isEmpty {
                                Button(action: {
                                    showAchievements = true
                                }) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "trophy.fill")
                                            .font(.caption)
                                        Text("\(achievements.count) Achievements")
                                            .font(.caption)
                                            .fontWeight(.semibold)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color.orange.opacity(0.2))
                                    .foregroundColor(.orange)
                                    .cornerRadius(20)
                                }
                            }
                        }
                        .padding(.top, 8)
                    }
                    
                    Text(userName.isEmpty ? "Find out how bad your spending really is" : "Let's roast \(userName)'s spending")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.top, 8)
                        .padding(.bottom, 30)
                    
                    // Main content
                    if chatState == .welcome || chatState == .askingCategory {
                        VStack(spacing: 20) {
                            Text("What did you waste money on this week?")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.bottom, 10)
                                .padding(.horizontal, 20)
                            
                            ScrollView {
                                LazyVGrid(columns: [
                                    GridItem(.flexible()),
                                    GridItem(.flexible())
                                ], spacing: 16) {
                                    ForEach(availableCategories.filter { cat in
                                        !userSpending.contains(where: { $0.name == cat.name })
                                    }) { category in
                                        CategoryButton(category: category) {
                                            selectCategory(category)
                                        }
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.bottom, 20)
                            }
                        }
                    } else if case .askingAmount = chatState {
                        VStack(spacing: 20) {
                            Text("\(currentCategory?.emoji ?? "") \(currentCategory?.name ?? "")")
                                .font(.title)
                                .foregroundColor(.white)
                            
                            Text("How much?")
                                .font(.headline)
                                .foregroundColor(.white.opacity(0.8))
                            
                            HStack {
                                Text("$")
                                    .font(.system(size: 50, weight: .bold))
                                    .foregroundColor(.white)
                                
                                TextField("0", text: $amountInput)
                                    .keyboardType(.decimalPad)
                                    .font(.system(size: 50, weight: .bold))
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.leading)
                                    .frame(width: 150)
                            }
                            .padding()
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(20)
                            
                            Button(action: submitAmount) {
                                Text("Continue")
                                    .font(.headline)
                                    .foregroundColor(.black)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(15)
                            }
                            .disabled(amountInput.isEmpty)
                            .opacity(amountInput.isEmpty ? 0.5 : 1.0)
                        }
                        .padding(.horizontal, 40)
                    } else if chatState == .addingMore {
                        ScrollView {
                            VStack(spacing: 15) {
                                Text("Added so far:")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.6))
                                
                                let total = userSpending.reduce(0.0) { $0 + $1.amount }
                                
                                // Weekly goal indicator
                                if weeklyGoal > 0 {
                                    VStack(spacing: 8) {
                                        HStack {
                                            Text("Weekly Goal: $\(Int(weeklyGoal))")
                                                .font(.caption)
                                                .foregroundColor(.white.opacity(0.7))
                                            Spacer()
                                            Text(total <= weeklyGoal ? "✅ On Track" : "⚠️ Over Budget")
                                                .font(.caption)
                                                .foregroundColor(total <= weeklyGoal ? .green : .red)
                                        }
                                        
                                        GeometryReader { geometry in
                                            ZStack(alignment: .leading) {
                                                Rectangle()
                                                    .fill(Color.white.opacity(0.2))
                                                    .frame(height: 8)
                                                    .cornerRadius(4)
                                                
                                                Rectangle()
                                                    .fill(total <= weeklyGoal ? Color.green : Color.red)
                                                    .frame(width: min(CGFloat(total / weeklyGoal) * geometry.size.width, geometry.size.width), height: 8)
                                                    .cornerRadius(4)
                                            }
                                        }
                                        .frame(height: 8)
                                    }
                                    .padding()
                                    .background(Color.white.opacity(0.05))
                                    .cornerRadius(12)
                                }
                                
                                ForEach(userSpending) { spending in
                                    HStack {
                                        Text("\(spending.emoji) \(spending.name)")
                                            .foregroundColor(.white)
                                        Spacer()
                                        Text("$\(Int(spending.amount))")
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                    }
                                    .padding()
                                    .background(Color.white.opacity(0.1))
                                    .cornerRadius(12)
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            removeSpending(spending)
                                        } label: {
                                            Label("Remove", systemImage: "trash")
                                        }
                                    }
                                }
                                
                                // Total
                                HStack {
                                    Text("Total")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Spacer()
                                    Text("$\(Int(total))")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(.orange)
                                }
                                .padding()
                                .background(Color.orange.opacity(0.2))
                                .cornerRadius(12)
                                
                                HStack(spacing: 12) {
                                    Button(action: addMoreSpending) {
                                        HStack {
                                            Image(systemName: "plus.circle.fill")
                                            Text("Add More")
                                        }
                                        .font(.headline)
                                        .foregroundColor(.black)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.white.opacity(0.9))
                                        .cornerRadius(15)
                                    }
                                    
                                    Button(action: getRoasted) {
                                        HStack {
                                            Image(systemName: "flame.fill")
                                            Text("Roast Me")
                                        }
                                        .font(.headline)
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(
                                            LinearGradient(
                                                gradient: Gradient(colors: [Color.orange, Color.red]),
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .cornerRadius(15)
                                        .shadow(color: .orange.opacity(0.5), radius: 10)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    
                    Spacer()
                }
            }
        }
        .onAppear {
            loadUserData()
            
            // Check if this is first launch
            hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
            
            if !hasCompletedOnboarding {
                showOnboarding = true
            } else {
                // Check if it's first birthday
                isFirstBirthday = UserDefaults.standard.bool(forKey: "isFirstBirthday")
                if isFirstBirthday {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        showBirthdayMessage = true
                    }
                    UserDefaults.standard.set(false, forKey: "isFirstBirthday")
                } else {
                    // Check if it's user's birthday
                    checkBirthday()
                }
                
                if chatState == .welcome {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        chatState = .askingCategory
                    }
                }
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(
                userName: $userName,
                roastIntensity: $roastIntensity,
                userBirthday: $userBirthday,
                onSave: saveUserData
            )
        }
        .sheet(isPresented: $showHistory) {
            HistoryView(history: history, onClear: clearHistory, onCompare: {
                showComparison = true
            })
        }
        .sheet(isPresented: $showWeeklyGoal) {
            WeeklyGoalView(weeklyGoal: $weeklyGoal, onSave: saveUserData)
        }
        .sheet(isPresented: $showComparison) {
            ComparisonView(history: history)
        }
        .sheet(isPresented: $showAchievements) {
            AchievementsView(achievements: achievements)
        }
        .fullScreenCover(isPresented: $showBirthdayMessage) {
            BirthdayAnimationView(userName: userName, isFirstBirthday: isFirstBirthday, onDismiss: {
                showBirthdayMessage = false
            })
        }
    }
    

    
    private func selectCategory(_ category: SpendingCategory) {
        currentCategory = category
        withAnimation {
            chatState = .askingAmount(category: category)
        }
    }
    
    private func submitAmount() {
        guard let amount = Double(amountInput), amount > 0, var category = currentCategory else { return }
        
        category.amount = amount
        userSpending.append(category)
        amountInput = ""
        
        withAnimation {
            chatState = .addingMore
        }
    }
    
    private func addMoreSpending() {
        withAnimation {
            chatState = .askingCategory
        }
    }
    
    private func getRoasted() {
        let roast = createRoast()
        messages.append(ChatMessage(text: roast, isBot: true))
        
        // Save to history
        saveToHistory(roast: roast)
        
        // Check for achievements
        checkAchievements()
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            chatState = .finalRoast
        }
    }
    
    private func removeSpending(_ spending: SpendingCategory) {
        withAnimation {
            userSpending.removeAll { $0.id == spending.id }
        }
    }
    
    private func saveToHistory(roast: String) {
        let totalSpent = userSpending.reduce(0.0) { $0 + $1.amount }
        var categories: [String: Double] = [:]
        for spending in userSpending {
            categories[spending.name] = spending.amount
        }
        
        let historyItem = RoastHistory(
            totalSpent: totalSpent,
            categories: categories,
            roastText: roast
        )
        
        history.insert(historyItem, at: 0)
        
        // Keep only last 10
        if history.count > 10 {
            history = Array(history.prefix(10))
        }
        
        saveUserData()
    }
    
    private func clearHistory() {
        history.removeAll()
        saveUserData()
    }
    
    private func saveUserData() {
        UserDefaults.standard.set(userName, forKey: "userName")
        UserDefaults.standard.set(roastIntensity.rawValue, forKey: "roastIntensity")
        UserDefaults.standard.set(weeklyGoal, forKey: "weeklyGoal")
        
        if let birthday = userBirthday {
            UserDefaults.standard.set(birthday, forKey: "userBirthday")
        }
        
        if let encoded = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(encoded, forKey: "roastHistory")
        }
        
        if let encoded = try? JSONEncoder().encode(achievements) {
            UserDefaults.standard.set(encoded, forKey: "achievements")
        }
    }
    
    private func loadUserData() {
        userName = UserDefaults.standard.string(forKey: "userName") ?? ""
        weeklyGoal = UserDefaults.standard.double(forKey: "weeklyGoal")
        userBirthday = UserDefaults.standard.object(forKey: "userBirthday") as? Date
        
        if let intensityString = UserDefaults.standard.string(forKey: "roastIntensity"),
           let intensity = RoastIntensity(rawValue: intensityString) {
            roastIntensity = intensity
        }
        
        if let historyData = UserDefaults.standard.data(forKey: "roastHistory"),
           let decoded = try? JSONDecoder().decode([RoastHistory].self, from: historyData) {
            history = decoded
        }
        
        if let achievementsData = UserDefaults.standard.data(forKey: "achievements"),
           let decoded = try? JSONDecoder().decode([Achievement].self, from: achievementsData) {
            achievements = decoded
        }
    }
    
    private func checkBirthday() {
        guard let birthday = userBirthday else { return }
        
        let calendar = Calendar.current
        let today = Date()
        
        let todayComponents = calendar.dateComponents([.month, .day], from: today)
        let birthdayComponents = calendar.dateComponents([.month, .day], from: birthday)
        
        if todayComponents.month == birthdayComponents.month &&
           todayComponents.day == birthdayComponents.day {
            // Check if we already showed birthday message today
            let lastShownKey = "lastBirthdayMessageDate"
            let lastShown = UserDefaults.standard.object(forKey: lastShownKey) as? Date
            
            if lastShown == nil || !calendar.isDate(lastShown!, inSameDayAs: today) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    showBirthdayMessage = true
                }
                UserDefaults.standard.set(today, forKey: lastShownKey)
            }
        }
    }
    
    private func checkAchievements() {
        let totalSpent = userSpending.reduce(0.0) { $0 + $1.amount }
        var newAchievements: [Achievement] = []
        
        // First roast
        if history.count == 1 && !hasAchievement(title: "First Roast") {
            newAchievements.append(Achievement(
                title: "First Roast",
                description: "You survived your first roast!",
                emoji: "🔥"
            ))
        }
        
        // Budget master (under $100)
        if totalSpent < 100 && !hasAchievement(title: "Budget Master") {
            newAchievements.append(Achievement(
                title: "Budget Master",
                description: "Spent less than $100 in a week",
                emoji: "💰"
            ))
        }
        
        // Big spender (over $500)
        if totalSpent > 500 && !hasAchievement(title: "Big Spender") {
            newAchievements.append(Achievement(
                title: "Big Spender",
                description: "Wow, you spent over $500 in a week!",
                emoji: "💸"
            ))
        }
        
        // Coffee addict
        if let coffeeAmount = userSpending.first(where: { $0.name == "Coffee" })?.amount,
           coffeeAmount > 50 && !hasAchievement(title: "Coffee Addict") {
            newAchievements.append(Achievement(
                title: "Coffee Addict",
                description: "Spent over $50 on coffee in a week",
                emoji: "☕️"
            ))
        }
        
        // Foodie
        if let foodAmount = userSpending.first(where: { $0.name == "Food & Dining" })?.amount,
           foodAmount > 150 && !hasAchievement(title: "Foodie") {
            newAchievements.append(Achievement(
                title: "Foodie",
                description: "Spent over $150 on food in a week",
                emoji: "🍔"
            ))
        }
        
        // Consistent tracker
        if history.count >= 5 && !hasAchievement(title: "Consistent Tracker") {
            newAchievements.append(Achievement(
                title: "Consistent Tracker",
                description: "Tracked spending 5 times",
                emoji: "📊"
            ))
        }
        
        // Goal achiever
        if weeklyGoal > 0 && totalSpent <= weeklyGoal && !hasAchievement(title: "Goal Achiever") {
            newAchievements.append(Achievement(
                title: "Goal Achiever",
                description: "Stayed within your weekly budget!",
                emoji: "🎯"
            ))
        }
        
        if !newAchievements.isEmpty {
            achievements.append(contentsOf: newAchievements)
            saveUserData()
            
            // Show achievements after user has had time to view roast (4 seconds)
            DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                showAchievements = true
            }
        }
    }
    
    private func hasAchievement(title: String) -> Bool {
        achievements.contains { $0.title == title }
    }
    
    private func resetChat() {
        withAnimation {
            messages.removeAll()
            userSpending.removeAll()
            currentCategory = nil
            amountInput = ""
            chatState = .askingCategory
        }
    }
    
    private func getSarcasticResponse(for category: SpendingCategory, amount: Double) -> String {
        let responses: [String: [String]] = [
            "Food & Dining": [
                "$\(Int(amount))? Your kitchen appliances are planning an intervention.",
                "Wow, $\(Int(amount)) on food you could've made for $20. Gordon Ramsay is personally offended.",
                "$\(Int(amount))... Your stove just updated its LinkedIn, it's looking for a new family.",
                "So you're basically renting an apartment AND paying restaurants' rent too. Smart.",
                "$\(Int(amount)) on eating out? Your grandma's homemade recipes are rolling in their graves.",
                "That's $\(Int(amount)) worth of 'I'm too lazy to cook'. At least own it."
            ],
            "Coffee": [
                "$\(Int(amount)) on coffee?! You know coffee beans cost like $12 for a MONTH, right? But go off, Starbucks CEO.",
                "Let me break this down: $\(Int(amount)) on bean water. Congratulations, you're a financial disaster with excellent taste in overpriced beverages.",
                "$\(Int(amount))? That's not a coffee habit, that's a cry for help with foam art.",
                "You spent $\(Int(amount)) on coffee? Your French press is in the cabinet sobbing.",
                "I'm convinced you don't even like coffee that much, you just enjoy burning money in liquid form.",
                "Plot twist: You could've bought a coffee machine for that. But nah, keep making baristas rich."
            ],
            "Shopping": [
                "$\(Int(amount)) on shopping? Let me guess - you 'needed' it. Your closet is already full of lies.",
                "Another $\(Int(amount)) on things collecting dust. Your credit card is filing for emotional damages.",
                "$\(Int(amount))... I bet you can't even remember what you bought. Retail therapy or retail amnesia?",
                "You really looked at your bank account and said 'make it hurt'. Mission accomplished, champ.",
                "Fun fact: $\(Int(amount)) could've been invested. Instead, it's probably a candle you'll never light.",
                "$\(Int(amount)) on shopping. Your future self just sent a very angry letter."
            ],
            "Entertainment": [
                "$\(Int(amount)) to be entertained? Netflix is $15. You paid THAT to avoid responsibilities.",
                "Spending $\(Int(amount)) to pretend you're not stressed about money. The irony is *chef's kiss*.",
                "$\(Int(amount)) on fun? Your savings account is having the OPPOSITE of fun right now.",
                "Let me get this straight: you spent $\(Int(amount)) on entertainment while your bank account provides FREE horror content?",
                "$\(Int(amount))? YouTube is free. Libraries are free. Nature is free. But sure, treat yourself.",
                "That's $\(Int(amount)) worth of avoiding your problems. Solid investment in denial!"
            ],
            "Transport": [
                "$\(Int(amount)) on transport? Your legs came FREE with your body, just FYI.",
                "$\(Int(amount)) to go places. Wow. Revolutionary. You could've walked and called it 'cardio'.",
                "Dropping $\(Int(amount)) on transport? The planet is crying AND your wallet is empty. Double whammy!",
                "$\(Int(amount))... You know bikes exist, right? Or is exercise too mainstream for you?",
                "You spent $\(Int(amount)) avoiding public transport like you're allergic to saving money.",
                "That's $\(Int(amount)) you paid to not use your perfectly functional legs. Laziness is expensive, huh?"
            ],
            "Groceries": [
                "$\(Int(amount)) on groceries? That's... actually responsible. Suspicious.",
                "Wait, you bought actual groceries? Are you feeling okay?",
                "$\(Int(amount)) on groceries. Look at you being a functional adult.",
                "Groceries? So you DO know how kitchens work. Character development.",
                "$\(Int(amount)) on food you'll actually cook? I'm impressed and confused."
            ],
            "Subscriptions": [
                "$\(Int(amount)) on subscriptions? Netflix, Spotify, Disney+, AND that gym you never use?",
                "How many streaming services do you NEED? Pick a lane.",
                "$\(Int(amount)) monthly on subscriptions you forgot about. Classic.",
                "You're basically donating to corporations at this point.",
                "$\(Int(amount))? Let me guess - you're 'definitely' canceling those next month."
            ],
            "Alcohol & Bars": [
                "$\(Int(amount)) on alcohol? Your liver and wallet are both concerned.",
                "Spending $\(Int(amount)) to forget your financial problems. Meta.",
                "$\(Int(amount)) at bars? You know liquor stores exist, right?",
                "That's $\(Int(amount)) you could've saved. But priorities, I guess.",
                "$\(Int(amount)) on drinks? Hope you're at least having fun being broke."
            ],
            "Fitness & Health": [
                "$\(Int(amount)) on fitness? Bold of you to assume money = motivation.",
                "Gym memberships you actually use? Revolutionary.",
                "$\(Int(amount)) on health. Your bank account is NOT healthy though.",
                "You spent $\(Int(amount)) to lift weights that could've been groceries.",
                "$\(Int(amount)) on fitness? Running outside is free but go off."
            ],
            "Beauty & Personal Care": [
                "$\(Int(amount)) on beauty products? Money can't buy good decisions though.",
                "Your skincare routine costs $\(Int(amount))? That's a CAR PAYMENT.",
                "$\(Int(amount)) on beauty? Your wallet is ugly crying right now.",
                "You know water and soap are like $3 total?",
                "$\(Int(amount)) on personal care? Hope you're taking care of that debt too."
            ],
            "Gaming": [
                "$\(Int(amount)) on gaming? Those pixels won't pay your bills.",
                "You spent $\(Int(amount)) in a virtual world while real bills exist?",
                "$\(Int(amount)) on games? Touch grass. It's free.",
                "Your gaming setup costs more than your savings account.",
                "$\(Int(amount))? Hope you're winning in-game because you're losing IRL."
            ],
            "Books & Education": [
                "$\(Int(amount)) on books? At least you're investing in knowledge... of how broke you are.",
                "Education is important. So is not being poor. Balance.",
                "$\(Int(amount)) on learning? YouTube tutorials are FREE.",
                "You spent $\(Int(amount)) on education but couldn't Google 'budgeting'?",
                "$\(Int(amount)) on books? Libraries are literally free knowledge temples."
            ],
            "Pet Care": [
                "$\(Int(amount)) on your pet? They don't even know what money is.",
                "Your pet eats better than you budget. Congrats.",
                "$\(Int(amount)) on pet care? They'd love you the same for free treats.",
                "You're spoiling an animal that licks its own butt.",
                "$\(Int(amount)) on pets? Hope they appreciate your financial sacrifice."
            ],
            "Travel": [
                "$\(Int(amount)) on travel? Your couch is free and RIGHT THERE.",
                "Traveling the world on a broke person budget. Ambitious.",
                "$\(Int(amount)) on travel? Your retirement fund is also a destination - bankruptcy.",
                "You're collecting experiences instead of savings. How poetic and poor.",
                "$\(Int(amount)) on travel? Google Earth is free btw."
            ],
            "Gifts": [
                "$\(Int(amount)) on gifts? Being generous when you're broke is called being dumb.",
                "You spent $\(Int(amount)) on others? Who's gifting YOU financial responsibility?",
                "$\(Int(amount)) on gifts? Your budget needs a gift of self-control.",
                "How generous. Your credit card is VERY impressed.",
                "$\(Int(amount)) gifting? Hope someone gifts you financial literacy."
            ]
        ]
        
        let categoryResponses = responses[category.name] ?? ["$\(Int(amount))? Interesting choice."]
        return categoryResponses.randomElement() ?? ""
    }
    
    private func createRoast() -> String {
        let totalSpending = userSpending.reduce(0.0) { $0 + $1.amount }
        
        let coffeeAmount = userSpending.first(where: { $0.name == "Coffee" })?.amount ?? 0
        let foodAmount = userSpending.first(where: { $0.name == "Food & Dining" })?.amount ?? 0
        let shoppingAmount = userSpending.first(where: { $0.name == "Shopping" })?.amount ?? 0
        let entertainmentAmount = userSpending.first(where: { $0.name == "Entertainment" })?.amount ?? 0
        let transportAmount = userSpending.first(where: { $0.name == "Transport" })?.amount ?? 0
        
        var roast = ""
        
        // Opening roast based on total and intensity
        if totalSpending > 500 {
            let openings: [String]
            switch roastIntensity {
            case .mild:
                openings = [
                    "$\(Int(totalSpending)) in one week is quite a bit! Maybe consider meal prepping next week?",
                    "That's $\(Int(totalSpending))... You might want to review your budget a little.",
                    "$\(Int(totalSpending)) weekly adds up fast. Just something to think about!",
                ]
            case .medium:
                openings = [
                    "$\(Int(totalSpending)) in ONE WEEK?! Your bank account just changed its locks.",
                    "So you casually dropped $\(Int(totalSpending)) this week like money grows on trees?",
                    "$\(Int(totalSpending))? That's impressive in the same way a dumpster fire is impressive."
                ]
            case .savage:
                openings = [
                    "HOLD UP. $\(Int(totalSpending)) in ONE WEEK?! That's not a budget, that's a financial suicide note. Your wallet filed for witness protection and your future self is in therapy.",
                    "$\(Int(totalSpending)) IN SEVEN DAYS?! Are you SPEEDRUNNING bankruptcy? Your retirement plan is 'die young' at this point. Financial advisors are using you as a cautionary tale.",
                    "WHAT THE ACTUAL HELL. $\(Int(totalSpending))??? Your great-grandkids just lost their inheritance. Your bank account looked at this and uninstalled itself.",
                ]
            }
            roast = openings.randomElement() ?? ""
        } else if totalSpending > 300 {
            let openings: [String]
            switch roastIntensity {
            case .mild:
                openings = [
                    "$\(Int(totalSpending)) per week is manageable, but there's room to save more.",
                    "You spent $\(Int(totalSpending)). Not terrible, but you could do better!",
                    "$\(Int(totalSpending)) weekly? You're doing okay, just keep an eye on it."
                ]
            case .medium:
                openings = [
                    "Okay so $\(Int(totalSpending)) weekly? That's $\(Int(totalSpending * 52)) a YEAR on this nonsense.",
                    "$\(Int(totalSpending)) per week? You're SPRINTING paycheck to paycheck. Slow down, Sonic.",
                    "You dropped $\(Int(totalSpending)) like it was nothing. Your savings account is judging you."
                ]
            case .savage:
                openings = [
                    "$\(Int(totalSpending)) weekly means you're blowing $\(Int(totalSpending * 52)) YEARLY on garbage. That's a used car. A vacation. A shred of financial dignity. But nah, you chose THIS.",
                    "You're torching $\(Int(totalSpending)) per week like you're allergic to retirement. Your 401k is EMPTY and so is your future. Keep it up, champ!",
                    "Let me spell it out: $\(Int(totalSpending)) weekly = financial disaster monthly. You're not living paycheck to paycheck, you're SPEEDRUNNING poverty."
                ]
            }
            roast = openings.randomElement() ?? ""
        } else if totalSpending > 150 {
            let openings: [String]
            switch roastIntensity {
            case .mild:
                openings = [
                    "$\(Int(totalSpending))? Pretty reasonable! Keep it up.",
                    "You spent $\(Int(totalSpending)). That's actually pretty good!",
                    "$\(Int(totalSpending)) weekly? You're doing fine, honestly."
                ]
            case .medium:
                openings = [
                    "$\(Int(totalSpending))? Not horrific, but definitely not winning 'Adult of the Year'.",
                    "You spent $\(Int(totalSpending)). That's... fine? Like a C+ in life.",
                    "$\(Int(totalSpending)) weekly? You're the financial equivalent of 'meh'."
                ]
            case .savage:
                openings = [
                    "$\(Int(totalSpending))? Wow, so mediocre it's almost impressive. You're the participation trophy of financial responsibility.",
                    "You spent $\(Int(totalSpending)). Congrats on being the human equivalent of beige. Not broke, not smart, just... existing.",
                    "$\(Int(totalSpending)) weekly means you're too scared to blow money AND too lazy to save it. Pick a side, coward."
                ]
            }
            roast = openings.randomElement() ?? ""
        } else {
            let openings: [String]
            switch roastIntensity {
            case .mild:
                openings = [
                    "Only $\(Int(totalSpending))? Great job! You're being really responsible.",
                    "$\(Int(totalSpending))? Impressive! Keep up the good work.",
                    "$\(Int(totalSpending)) total? You're doing fantastic!"
                ]
            case .medium:
                openings = [
                    "Wait... only $\(Int(totalSpending))? Are you okay? This is suspiciously responsible.",
                    "$\(Int(totalSpending))? I'm... actually impressed. This is probably a fluke though.",
                    "Only $\(Int(totalSpending))? Okay fine, you're doing alright."
                ]
            case .savage:
                openings = [
                    "$\(Int(totalSpending))? Either you're lying or you forgot half your purchases. Nobody's this good. What are you hiding?",
                    "Only $\(Int(totalSpending))? Wow. Your life must be SO exciting. Do you also fold your socks by color? Live a little, you robot.",
                    "$\(Int(totalSpending))? Cool. You're financially responsible. You're also probably boring at parties. Balance, friend. Balance."
                ]
            }
            roast = openings.randomElement() ?? ""
        }
        
        // Add specific category burns
        var extraBurns: [String] = []
        
        if coffeeAmount > 50 {
            extraBurns.append("And seriously, $\(Int(coffeeAmount)) on COFFEE?! You're not a coffee enthusiast, you're a financial arsonist with a caffeine problem. Buy a French press and join the rest of us in reality.")
        } else if coffeeAmount > 30 {
            extraBurns.append("$\(Int(coffeeAmount)) on coffee? You're literally pouring money down your throat. Your barista knows your name AND your bad decisions.")
        }
        
        if foodAmount > 150 {
            extraBurns.append("You spent $\(Int(foodAmount)) eating out? WHAT ARE YOU ORDERING, GOLD-PLATED SUSHI?! Your kitchen hasn't seen you in so long it filed a missing person report.")
        } else if foodAmount > 80 {
            extraBurns.append("$\(Int(foodAmount)) on food delivery? Congratulations, you're personally funding every restaurant owner's vacation. Your oven is literally cobwebs at this point.")
        }
        
        if shoppingAmount > 100 {
            extraBurns.append("Oh and let's talk about the $\(Int(shoppingAmount)) shopping spree. What did you even buy? Actually, don't tell me. I already know it's sitting unopened in your closet right now.")
        }
        
        if entertainmentAmount > 80 {
            extraBurns.append("$\(Int(entertainmentAmount)) on entertainment? You're entertaining everyone except your bank balance. Libraries are FREE but sure, keep hemorrhaging cash.")
        }
        
        if transportAmount > 60 {
            extraBurns.append("And $\(Int(transportAmount)) on transport? Walk. Bike. Teleport. I don't care. Your legs didn't ask to be disrespected like this.")
        }
        
        if coffeeAmount > 25 && foodAmount > 80 {
            extraBurns.append("Between coffee and eating out, you're basically a restaurant's favorite customer and your own worst enemy. They should name a menu item after you: 'The Bad Decision'.")
        }
        
        if shoppingAmount > 80 && entertainmentAmount > 60 {
            extraBurns.append("You're shopping AND paying for entertainment? Pick a struggle. Actually, your bank account already picked one for you: poverty.")
        }
        
        // Combine roasts
        if !extraBurns.isEmpty {
            roast += " " + extraBurns.prefix(2).joined(separator: " ")
        }
        
        // Closing line
        let closings = [
            " But hey, at least you're consistent... consistently broke.",
            " Congrats on speedrunning financial regret!",
            " Your bank account needs therapy after this week.",
            " Anyway, good luck explaining this to your future self.",
            " Hope that dopamine hit was worth it, champ.",
            " Your credit score felt that from here.",
            " Financial advisors everywhere just shuddered.",
            " This is why we can't have nice things... or savings."
        ]
        
        roast += closings.randomElement() ?? ""
        
        return roast
    }
}

// Category button
struct CategoryButton: View {
    let category: SpendingCategory
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Text(category.emoji)
                    .font(.system(size: 50))
                
                Text(category.name)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 130)
            .background(Color.white.opacity(0.15))
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
            )
        }
    }
}

// Shareable roast card
struct RoastCardView: View {
    let userSpending: [SpendingCategory]
    let roastText: String
    let onTryAgain: () -> Void
    
    var totalSpent: Double {
        userSpending.reduce(0) { $0 + $1.amount }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Scrollable roast content
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 12) {
                        Text("🔥")
                            .font(.system(size: 70))
                        
                        Text("YOU GOT ROASTED")
                            .font(.system(size: 28, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("Weekly Spending: $\(Int(totalSpent))")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.orange)
                    }
                    .padding(.top, 30)
                    
                    // Breakdown
                    VStack(spacing: 12) {
                        ForEach(userSpending) { spending in
                            HStack {
                                Text(spending.emoji)
                                    .font(.title2)
                                
                                Text(spending.name)
                                    .font(.body)
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Text("$\(Int(spending.amount))")
                                    .font(.headline)
                                    .foregroundColor(.white)
                            }
                            .padding()
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal, 30)
                    
                    // The Roast
                    VStack(spacing: 16) {
                        HStack {
                            Image(systemName: "flame.fill")
                                .foregroundColor(.orange)
                            Text("THE ROAST")
                                .font(.caption)
                                .fontWeight(.black)
                                .foregroundColor(.white)
                            Image(systemName: "flame.fill")
                                .foregroundColor(.orange)
                        }
                        
                        Text(roastText)
                            .font(.body)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .lineSpacing(6)
                            .padding(24)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.orange.opacity(0.3), Color.red.opacity(0.3)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .cornerRadius(20)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.orange.opacity(0.5), lineWidth: 2)
                            )
                    }
                    .padding(.horizontal, 30)
                    
                    // Footer
                    Text("Roast My Spending")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                        .padding(.bottom, 20)
                }
            }
            
            // Bottom button
            VStack(spacing: 12) {
                Button(action: onTryAgain) {
                    HStack {
                        Image(systemName: "arrow.counterclockwise")
                        Text("Try Again")
                            .fontWeight(.bold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.orange, Color.red]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(15)
                    .shadow(color: .orange.opacity(0.5), radius: 10)
                }
            }
            .padding(.horizontal, 30)
            .padding(.vertical, 20)
            .background(Color.black.opacity(0.3))
        }
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.black, Color.gray.opacity(0.9)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
}

// Typing indicator animation
struct TypingIndicator: View {
    @State private var animationOffsets: [CGFloat] = [0, 0, 0]
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<3) { index in
                Circle()
                    .fill(Color.white.opacity(0.9))
                    .frame(width: 10, height: 10)
                    .offset(y: animationOffsets[index])
            }
        }
        .onAppear {
            startAnimation()
        }
    }
    
    private func startAnimation() {
        for index in 0..<3 {
            withAnimation(
                Animation.easeInOut(duration: 0.6)
                    .repeatForever()
                    .delay(Double(index) * 0.2)
            ) {
                animationOffsets[index] = -8
            }
        }
    }
}

// Onboarding View
struct OnboardingView: View {
    let onComplete: () -> Void
    @State private var currentPage = 0
    @State private var userName: String = ""
    @State private var userBirthday: Date?
    @State private var showBirthdayPicker: Bool = false
    @State private var tempBirthday: Date = Date()
    
    let pages: [(emoji: String, title: String, description: String)] = [
        ("💸", "Welcome to\nRoast My Spending", "Get brutally honest feedback about your spending habits. No judgment... just pure, unfiltered roasting."),
        ("🔥", "Track Your Spending", "Add your weekly expenses across categories like food, coffee, shopping, and more."),
        ("😅", "Get Roasted", "Our AI will sarcastically judge your financial decisions. Choose from mild, medium, or savage intensity."),
        ("🎯", "Set Goals & Win", "Set weekly budgets, track your progress, and unlock achievements as you improve your spending habits.")
    ]
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [Color.black, Color.gray.opacity(0.9)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    if currentPage < pages.count - 1 {
                        Button(action: {
                            withAnimation {
                                currentPage = pages.count - 1
                            }
                        }) {
                            Text("Skip")
                                .foregroundColor(.white.opacity(0.6))
                                .padding()
                        }
                    }
                }
                
                Spacer()
                
                // Content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        VStack(spacing: 30) {
                            Text(pages[index].emoji)
                                .font(.system(size: 100))
                                .padding(.top, 40)
                            
                            Text(pages[index].title)
                                .font(.system(size: 36, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .lineSpacing(8)
                            
                            Text(pages[index].description)
                                .font(.body)
                                .foregroundColor(.white.opacity(0.8))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                                .lineSpacing(6)
                            
                            // Name and birthday input on last page
                            if index == pages.count - 1 {
                                VStack(spacing: 20) {
                                    Text("Personalize Your Experience")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                        .padding(.top, 20)
                                    
                                    VStack(spacing: 12) {
                                        TextField("Your name (optional)", text: $userName)
                                            .textFieldStyle(RoundedBorderTextFieldStyle())
                                            .font(.body)
                                            .frame(maxWidth: 300)
                                        
                                        Button(action: {
                                            showBirthdayPicker = true
                                            if let birthday = userBirthday {
                                                tempBirthday = birthday
                                            }
                                        }) {
                                            HStack {
                                                Image(systemName: "calendar")
                                                    .foregroundColor(.orange)
                                                
                                                if let birthday = userBirthday {
                                                    Text(birthday, style: .date)
                                                        .foregroundColor(.white)
                                                } else {
                                                    Text("Add birthday (optional)")
                                                        .foregroundColor(.white.opacity(0.6))
                                                }
                                                
                                                Spacer()
                                                
                                                Image(systemName: "chevron.right")
                                                    .foregroundColor(.white.opacity(0.3))
                                                    .font(.caption)
                                            }
                                            .padding()
                                            .frame(maxWidth: 300)
                                            .background(Color.white.opacity(0.1))
                                            .cornerRadius(8)
                                        }
                                    }
                                }
                            }
                            
                            Spacer()
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentPage)
                
                // Page indicator
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? Color.orange : Color.white.opacity(0.3))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.bottom, 20)
                
                // Action button
                Button(action: {
                    if currentPage < pages.count - 1 {
                        withAnimation {
                            currentPage += 1
                        }
                    } else {
                        // Save name and birthday if provided
                        if !userName.isEmpty {
                            UserDefaults.standard.set(userName, forKey: "userName")
                        }
                        if let birthday = userBirthday {
                            UserDefaults.standard.set(birthday, forKey: "userBirthday")
                            
                            // Check if today is their birthday
                            let calendar = Calendar.current
                            let today = Date()
                            let todayComponents = calendar.dateComponents([.month, .day], from: today)
                            let birthdayComponents = calendar.dateComponents([.month, .day], from: birthday)
                            
                            if todayComponents.month == birthdayComponents.month &&
                               todayComponents.day == birthdayComponents.day {
                                UserDefaults.standard.set(true, forKey: "isFirstBirthday")
                            }
                        }
                        onComplete()
                    }
                }) {
                    Text(currentPage < pages.count - 1 ? "Next" : "Get Started")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.orange, Color.red]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(15)
                        .shadow(color: .orange.opacity(0.5), radius: 10)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showBirthdayPicker) {
            NavigationView {
                ZStack {
                    Color.black.ignoresSafeArea()
                    
                    VStack(spacing: 30) {
                        Text("🎂")
                            .font(.system(size: 60))
                        
                        Text("When's your birthday?")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("We'll send you a special message!")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                        
                        DatePicker("Birthday", selection: $tempBirthday, displayedComponents: .date)
                            .datePickerStyle(.wheel)
                            .labelsHidden()
                            .colorScheme(.dark)
                        
                        Button(action: {
                            userBirthday = tempBirthday
                            showBirthdayPicker = false
                        }) {
                            Text("Save Birthday")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.orange, Color.red]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(15)
                        }
                        .padding(.horizontal, 30)
                    }
                }
                .navigationTitle("Birthday")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Skip") {
                            showBirthdayPicker = false
                        }
                        .foregroundColor(.white)
                    }
                }
                .toolbarBackground(Color.black, for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
            }
        }
    }
}

// Weekly Goal View
struct WeeklyGoalView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var weeklyGoal: Double
    @State private var goalInput: String = ""
    let onSave: () -> Void
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 24) {
                    Image(systemName: "target")
                        .font(.system(size: 60))
                        .foregroundColor(.orange)
                        .padding(.top, 40)
                    
                    Text("Set Your Weekly Goal")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Track your spending against a weekly budget")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                    
                    HStack {
                        Text("$")
                            .font(.system(size: 40, weight: .bold))
                            .foregroundColor(.white)
                        
                        TextField("0", text: $goalInput)
                            .keyboardType(.decimalPad)
                            .font(.system(size: 40, weight: .bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.leading)
                            .frame(width: 150)
                    }
                    .padding()
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(20)
                    
                    if weeklyGoal > 0 {
                        Text("Current goal: $\(Int(weeklyGoal))")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        if let goal = Double(goalInput), goal > 0 {
                            weeklyGoal = goal
                            onSave()
                            dismiss()
                        }
                    }) {
                        Text("Set Goal")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.orange, Color.red]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(15)
                    }
                    .disabled(goalInput.isEmpty)
                    .opacity(goalInput.isEmpty ? 0.5 : 1.0)
                    .padding(.horizontal, 30)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("Weekly Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
            .toolbarBackground(Color.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .onAppear {
                if weeklyGoal > 0 {
                    goalInput = String(Int(weeklyGoal))
                }
            }
        }
    }
}

// Achievements View
struct AchievementsView: View {
    @Environment(\.dismiss) var dismiss
    let achievements: [Achievement]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                if achievements.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "trophy")
                            .font(.system(size: 60))
                            .foregroundColor(.white.opacity(0.3))
                        
                        Text("No Achievements Yet")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("Keep tracking your spending to earn achievements!")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            Text("🎉 New Achievements!")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.top, 20)
                            
                            ForEach(achievements.sorted(by: { $0.dateEarned > $1.dateEarned })) { achievement in
                                HStack(spacing: 16) {
                                    Text(achievement.emoji)
                                        .font(.system(size: 50))
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(achievement.title)
                                            .font(.headline)
                                            .foregroundColor(.white)
                                        
                                        Text(achievement.description)
                                            .font(.subheadline)
                                            .foregroundColor(.white.opacity(0.7))
                                        
                                        Text(achievement.dateEarned, style: .date)
                                            .font(.caption)
                                            .foregroundColor(.white.opacity(0.5))
                                    }
                                    
                                    Spacer()
                                }
                                .padding()
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.orange.opacity(0.3), Color.red.opacity(0.3)]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(16)
                            }
                        }
                        .padding(20)
                    }
                }
            }
            .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.orange)
                }
            }
            .toolbarBackground(Color.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }
}

// Comparison View
struct ComparisonView: View {
    @Environment(\.dismiss) var dismiss
    let history: [RoastHistory]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                if history.count < 2 {
                    VStack(spacing: 16) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 60))
                            .foregroundColor(.white.opacity(0.3))
                        
                        Text("Not Enough Data")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("Track your spending at least twice to see comparisons")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 24) {
                            // Average spending
                            let average = history.reduce(0.0) { $0 + $1.totalSpent } / Double(history.count)
                            let lastSpending = history.first?.totalSpent ?? 0
                            let difference = lastSpending - average
                            
                            VStack(spacing: 12) {
                                Text("Your Stats")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                
                                HStack(spacing: 30) {
                                    VStack {
                                        Text("$\(Int(average))")
                                            .font(.title)
                                            .fontWeight(.bold)
                                            .foregroundColor(.orange)
                                        Text("Average")
                                            .font(.caption)
                                            .foregroundColor(.white.opacity(0.6))
                                    }
                                    
                                    VStack {
                                        Text("$\(Int(lastSpending))")
                                            .font(.title)
                                            .fontWeight(.bold)
                                            .foregroundColor(difference > 0 ? .red : .green)
                                        Text("Last Week")
                                            .font(.caption)
                                            .foregroundColor(.white.opacity(0.6))
                                    }
                                }
                                .padding()
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(16)
                                
                                if difference > 0 {
                                    Text("You spent $\(Int(abs(difference))) MORE than your average 📈")
                                        .font(.subheadline)
                                        .foregroundColor(.red)
                                } else if difference < 0 {
                                    Text("You spent $\(Int(abs(difference))) LESS than your average 📉")
                                        .font(.subheadline)
                                        .foregroundColor(.green)
                                } else {
                                    Text("Right on average!")
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.7))
                                }
                            }
                            .padding(.top, 20)
                            
                            Divider()
                                .background(Color.white.opacity(0.3))
                            
                            // Category breakdown
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Top Spending Categories")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                let categoryTotals = calculateCategoryTotals()
                                
                                ForEach(categoryTotals.sorted(by: { $0.value > $1.value }).prefix(5), id: \.key) { category, total in
                                    HStack {
                                        Text(getCategoryEmoji(category))
                                        Text(category)
                                            .foregroundColor(.white)
                                        Spacer()
                                        Text("$\(Int(total))")
                                            .fontWeight(.bold)
                                            .foregroundColor(.orange)
                                    }
                                    .padding()
                                    .background(Color.white.opacity(0.1))
                                    .cornerRadius(12)
                                }
                            }
                        }
                        .padding(20)
                    }
                }
            }
            .navigationTitle("Spending Insights")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.orange)
                }
            }
            .toolbarBackground(Color.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }
    
    private func calculateCategoryTotals() -> [String: Double] {
        var totals: [String: Double] = [:]
        
        for item in history {
            for (category, amount) in item.categories {
                totals[category, default: 0] += amount
            }
        }
        
        return totals
    }
    
    private func getCategoryEmoji(_ category: String) -> String {
        switch category {
        case "Food & Dining": return "🍔"
        case "Coffee": return "☕️"
        case "Shopping": return "🛍️"
        case "Entertainment": return "🎬"
        case "Transport": return "🚗"
        default: return "💰"
        }
    }
}

// Settings View
struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var userName: String
    @Binding var roastIntensity: RoastIntensity
    @Binding var userBirthday: Date?
    let onSave: () -> Void
    @State private var showTerms = false
    @State private var showPrivacy = false
    @State private var showBirthdayPicker = false
    @State private var tempBirthday: Date = Date()
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // User name section
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Your Name (Optional)")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            TextField("Enter your name", text: $userName)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .font(.body)
                        }
                        
                        Divider()
                            .background(Color.white.opacity(0.3))
                        
                        // Birthday section
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Birthday (Optional)")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            Button(action: {
                                showBirthdayPicker = true
                                if let birthday = userBirthday {
                                    tempBirthday = birthday
                                }
                            }) {
                                HStack {
                                    if let birthday = userBirthday {
                                        Text(birthday, style: .date)
                                            .foregroundColor(.white)
                                    } else {
                                        Text("Set your birthday")
                                            .foregroundColor(.white.opacity(0.6))
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "calendar")
                                        .foregroundColor(.orange)
                                }
                                .padding()
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(12)
                            }
                            
                            if userBirthday != nil {
                                Button(action: {
                                    userBirthday = nil
                                }) {
                                    Text("Remove Birthday")
                                        .font(.caption)
                                        .foregroundColor(.red)
                                }
                            }
                        }
                        
                        Divider()
                            .background(Color.white.opacity(0.3))
                        
                        // Roast intensity section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Roast Intensity")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            ForEach(RoastIntensity.allCases, id: \.self) { intensity in
                                Button(action: {
                                    roastIntensity = intensity
                                }) {
                                    HStack {
                                        Image(systemName: roastIntensity == intensity ? "checkmark.circle.fill" : "circle")
                                            .foregroundColor(roastIntensity == intensity ? .orange : .white.opacity(0.5))
                                        
                                        Text(intensity.rawValue)
                                            .foregroundColor(.white)
                                        
                                        Spacer()
                                    }
                                    .padding()
                                    .background(
                                        roastIntensity == intensity ?
                                        Color.orange.opacity(0.2) :
                                        Color.white.opacity(0.1)
                                    )
                                    .cornerRadius(12)
                                }
                            }
                        }
                        
                        Divider()
                            .background(Color.white.opacity(0.3))
                        
                        // Features section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Features")
                                .font(.headline)
                                .foregroundColor(.white)
                            

                        }
                        
                        Divider()
                            .background(Color.white.opacity(0.3))
                        
                        // Legal section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Legal")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            Button(action: {
                                showTerms = true
                            }) {
                                HStack {
                                    Text("Terms & Conditions")
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.white.opacity(0.5))
                                }
                                .padding()
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(12)
                            }
                            
                            Button(action: {
                                showPrivacy = true
                            }) {
                                HStack {
                                    Text("Privacy Policy")
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.white.opacity(0.5))
                                }
                                .padding()
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(12)
                            }
                        }
                        
                        // App info
                        VStack(spacing: 4) {
                            Text("Roast My Spending")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.5))
                            
                            Text("Version 1.0.0")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.4))
                        }
                        .padding(.top, 20)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        onSave()
                        dismiss()
                    }
                    .foregroundColor(.orange)
                    .fontWeight(.bold)
                }
            }
            .toolbarBackground(Color.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .sheet(isPresented: $showTerms) {
                TermsAndConditionsView()
            }
            .sheet(isPresented: $showPrivacy) {
                PrivacyPolicyView()
            }
            .sheet(isPresented: $showBirthdayPicker) {
                NavigationView {
                    ZStack {
                        Color.black.ignoresSafeArea()
                        
                        VStack(spacing: 20) {
                            DatePicker("Birthday", selection: $tempBirthday, displayedComponents: .date)
                                .datePickerStyle(.wheel)
                                .labelsHidden()
                                .colorScheme(.dark)
                            
                            Button(action: {
                                userBirthday = tempBirthday
                                showBirthdayPicker = false
                            }) {
                                Text("Set Birthday")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(
                                        LinearGradient(
                                            gradient: Gradient(colors: [Color.orange, Color.red]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(15)
                            }
                            .padding(.horizontal, 30)
                        }
                    }
                    .navigationTitle("Select Birthday")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button("Cancel") {
                                showBirthdayPicker = false
                            }
                            .foregroundColor(.white)
                        }
                    }
                    .toolbarBackground(Color.black, for: .navigationBar)
                    .toolbarBackground(.visible, for: .navigationBar)
                }
            }
        }
    }
}

// History View
struct HistoryView: View {
    @Environment(\.dismiss) var dismiss
    let history: [RoastHistory]
    let onClear: () -> Void
    let onCompare: () -> Void
    @State private var showClearAlert = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                if history.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 60))
                            .foregroundColor(.white.opacity(0.3))
                        
                        Text("No History Yet")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("Your roast history will appear here")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.6))
                    }
                } else {
                    VStack(spacing: 0) {
                        // Insights button
                        Button(action: {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                onCompare()
                            }
                        }) {
                            HStack {
                                Image(systemName: "chart.line.uptrend.xyaxis")
                                Text("View Spending Insights")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.orange, Color.red]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        
                        ScrollView {
                            VStack(spacing: 16) {
                                ForEach(history) { item in
                                    HistoryItemView(item: item)
                                }
                            }
                            .padding(20)
                        }
                    }
                }
            }
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
                
                if !history.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Clear") {
                            showClearAlert = true
                        }
                        .foregroundColor(.red)
                    }
                }
            }
            .toolbarBackground(Color.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .alert("Clear History", isPresented: $showClearAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Clear All", role: .destructive) {
                    onClear()
                }
            } message: {
                Text("Are you sure you want to clear all history?")
            }
        }
    }
}

// History item view
struct HistoryItemView: View {
    let item: RoastHistory
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.date, style: .date)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                    
                    Text("$\(Int(item.totalSpent)) spent")
                        .font(.headline)
                        .foregroundColor(.orange)
                }
                
                Spacer()
                
                Button(action: {
                    withAnimation {
                        isExpanded.toggle()
                    }
                }) {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            
            if isExpanded {
                Divider()
                    .background(Color.white.opacity(0.3))
                
                // Categories
                VStack(alignment: .leading, spacing: 8) {
                    Text("Breakdown:")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                    
                    ForEach(Array(item.categories.keys.sorted()), id: \.self) { key in
                        HStack {
                            Text(key)
                                .font(.subheadline)
                                .foregroundColor(.white)
                            Spacer()
                            Text("$\(Int(item.categories[key] ?? 0))")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                }
                
                Divider()
                    .background(Color.white.opacity(0.3))
                
                // Roast
                Text(item.roastText)
                    .font(.callout)
                    .foregroundColor(.white.opacity(0.9))
                    .italic()
            }
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(16)
    }
}

// Terms and Conditions View
struct TermsAndConditionsView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Terms & Conditions")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.bottom, 10)
                        
                        Group {
                            Text("1. Acceptance of Terms")
                                .font(.headline)
                                .foregroundColor(.orange)
                            
                            Text("By using Roast My Spending, you agree to be roasted. We mean it. We will sarcastically judge your financial decisions, and you're signing up for it willingly.")
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.bottom, 8)
                            
                            Text("2. Entertainment Purposes Only")
                                .font(.headline)
                                .foregroundColor(.orange)
                            
                            Text("This app is for entertainment purposes only. Our roasts are jokes (savage ones, but still jokes). We're not actual financial advisors, and you shouldn't take our sarcasm as real financial advice. Please consult a professional for actual money management help.")
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.bottom, 8)
                            
                            Text("3. Data Storage")
                                .font(.headline)
                                .foregroundColor(.orange)
                            
                            Text("All your spending data and roast history are stored locally on your device. We don't send your financial embarrassments to any servers. Your secrets are safe with us (and your phone).")
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.bottom, 8)
                            
                            Text("4. No Liability")
                                .font(.headline)
                                .foregroundColor(.orange)
                            
                            Text("We're not responsible if our roasts hurt your feelings or motivate you to make actual financial changes. Any emotional damage from brutal truth-telling is entirely your responsibility for using this app.")
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.bottom, 8)
                            
                            Text("5. Accuracy")
                                .font(.headline)
                                .foregroundColor(.orange)
                            
                            Text("You're responsible for entering accurate spending amounts. If you lie about your spending, you'll only be lying to yourself (and getting a less accurate roast).")
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.bottom, 8)
                            
                            Text("6. Updates")
                                .font(.headline)
                                .foregroundColor(.orange)
                            
                            Text("We may update these terms occasionally to make them even more sarcastic. Continued use means you accept the new terms and our increasingly creative insults.")
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.bottom, 8)
                        }
                        
                        Text("Last Updated: April 16, 2026")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))
                            .padding(.top, 20)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Terms & Conditions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.orange)
                }
            }
            .toolbarBackground(Color.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }
}

// Privacy Policy View
struct PrivacyPolicyView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Privacy Policy")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.bottom, 10)
                        
                        Group {
                            Text("Your Privacy Matters")
                                .font(.headline)
                                .foregroundColor(.orange)
                            
                            Text("We take your privacy seriously (unlike your spending habits). This policy explains how we handle your data.")
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.bottom, 8)
                            
                            Text("What We Collect")
                                .font(.headline)
                                .foregroundColor(.orange)
                            
                            Text("• Your name (if you choose to provide it)\n• Spending categories and amounts you manually enter\n• Your roast intensity preference\n• History of your past roasts")
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.bottom, 8)
                            
                            Text("What We DON'T Collect")
                                .font(.headline)
                                .foregroundColor(.orange)
                            
                            Text("• We don't access your bank accounts\n• We don't track your location\n• We don't collect personal identifiers\n• We don't sell your data to anyone\n• We don't send your data to external servers")
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.bottom, 8)
                            
                            Text("How We Store Your Data")
                                .font(.headline)
                                .foregroundColor(.orange)
                            
                            Text("All data is stored locally on your device using UserDefaults. This means:\n• Your data never leaves your phone\n• We can't see what you're spending on\n• If you delete the app, all data is deleted\n• No cloud syncing, no servers, no tracking")
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.bottom, 8)
                            
                            Text("How We Use Your Data")
                                .font(.headline)
                                .foregroundColor(.orange)
                            
                            Text("We use your spending information solely to:\n• Generate personalized roasts\n• Show you your spending history\n• Address you by name (if provided)\n• Adjust roast intensity to your preference")
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.bottom, 8)
                            
                            Text("Your Rights")
                                .font(.headline)
                                .foregroundColor(.orange)
                            
                            Text("You have complete control:\n• Delete history anytime from the History tab\n• Clear your name from Settings\n• Uninstall the app to remove all data\n• Your data belongs to you, not us")
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.bottom, 8)
                            
                            Text("Third-Party Services")
                                .font(.headline)
                                .foregroundColor(.orange)
                            
                            Text("We don't use any third-party analytics, advertising, or tracking services. Zero. Nada. None.")
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.bottom, 8)
                            
                            Text("Contact")
                                .font(.headline)
                                .foregroundColor(.orange)
                            
                            Text("If you have privacy concerns or questions, you can contact us at: privacy@roastmyspending.app")
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.bottom, 8)
                        }
                        
                        Text("Last Updated: April 16, 2026")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))
                            .padding(.top, 20)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Privacy Policy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.orange)
                }
            }
            .toolbarBackground(Color.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }
}

// Birthday Animation View
struct BirthdayAnimationView: View {
    let userName: String
    let isFirstBirthday: Bool
    let onDismiss: () -> Void
    @State private var balloons: [BalloonData] = []
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [Color.black, Color.gray.opacity(0.9)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Animated balloons
            ForEach(balloons) { balloon in
                BalloonView(balloon: balloon)
            }
            
            // Birthday message
            VStack(spacing: 30) {
                Text("🎂")
                    .font(.system(size: 100))
                    .scaleEffect(1.0)
                
                VStack(spacing: 12) {
                    Text("Happy Birthday!")
                        .font(.system(size: 42, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    if !userName.isEmpty {
                        Text(userName)
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.yellow)
                    }
                }
                
                Text(isFirstBirthday ? 
                     "What a perfect day to start tracking your spending! 🎉\n\nLet's see how you celebrate... financially speaking." :
                     "Another year older, another year to make questionable financial decisions. At least you're consistent! 🎉")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .lineSpacing(6)
                
                Button(action: onDismiss) {
                    HStack {
                        Image(systemName: "party.popper.fill")
                        Text("Thanks!")
                            .fontWeight(.bold)
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: 250)
                    .padding()
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.orange, Color.red]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(15)
                    .shadow(color: .black.opacity(0.3), radius: 10)
                }
                .padding(.top, 20)
            }
            .padding()
        }
        .onAppear {
            generateBalloons()
        }
    }
    
    private func generateBalloons() {
        let balloonColors: [Color] = [.red, .blue, .green, .yellow, .purple, .orange, .pink]
        
        for i in 0..<15 {
            let balloon = BalloonData(
                id: UUID(),
                color: balloonColors.randomElement() ?? .red,
                xPosition: CGFloat.random(in: 0...1),
                delay: Double(i) * 0.3
            )
            balloons.append(balloon)
        }
    }
}

struct BalloonData: Identifiable {
    let id: UUID
    let color: Color
    let xPosition: CGFloat
    let delay: Double
}

struct BalloonView: View {
    let balloon: BalloonData
    @State private var yOffset: CGFloat = UIScreen.main.bounds.height + 100
    @State private var rotation: Double = 0
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Balloon
                Circle()
                    .fill(balloon.color)
                    .frame(width: 50, height: 50)
                    .overlay(
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.white.opacity(0.3), Color.clear]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                    .shadow(color: balloon.color.opacity(0.5), radius: 5)
                
                // String
                Rectangle()
                    .fill(Color.white.opacity(0.6))
                    .frame(width: 1, height: 40)
            }
            .rotationEffect(.degrees(rotation))
            .position(
                x: balloon.xPosition * geometry.size.width,
                y: yOffset
            )
            .onAppear {
                withAnimation(
                    Animation.linear(duration: Double.random(in: 8...12))
                        .delay(balloon.delay)
                        .repeatForever(autoreverses: false)
                ) {
                    yOffset = -150
                }
                
                withAnimation(
                    Animation.easeInOut(duration: 2)
                        .repeatForever(autoreverses: true)
                ) {
                    rotation = Double.random(in: -15...15)
                }
            }
        }
    }
}

// Floating emojis background
struct FloatingEmojisBackground: View {
    private let emojis = ["💸", "💰", "💳", "🔥", "😅", "😬", "💀", "🤑", "📉", "😭"]
    private let positions: [(x: CGFloat, y: CGFloat)] = [
        (0.1, 0.15), (0.85, 0.1), (0.2, 0.35), (0.75, 0.3),
        (0.1, 0.55), (0.9, 0.5), (0.15, 0.75), (0.8, 0.7),
        (0.5, 0.2), (0.45, 0.85)
    ]
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(0..<emojis.count, id: \.self) { index in
                    Text(emojis[index])
                        .font(.system(size: 40))
                        .opacity(0.15)
                        .rotationEffect(.degrees(Double.random(in: -15...15)))
                        .position(
                            x: positions[index].x * geometry.size.width,
                            y: positions[index].y * geometry.size.height
                        )
                }
            }
        }
        .ignoresSafeArea()
    }
}

#Preview {
    ContentView()
}
