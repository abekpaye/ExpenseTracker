//
//  Expense.swift
//  ExpenseTracker
//
//  Created by Arthur on 03.02.2026.
//

import Foundation

struct Expense: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var amount: Double
    var category: ExpenseCategory
    var date: Date
    var comment: String?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case amount
        case category
        case date
        case comment
    }

    init(id: UUID, title: String, amount: Double, category: ExpenseCategory, date: Date, comment: String?) {
        self.id = id
        self.title = title
        self.amount = amount
        self.category = category
        self.date = date
        self.comment = comment
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let idString = try container.decode(String.self, forKey: .id)
        guard let uuid = UUID(uuidString: idString) else {
            throw DecodingError.dataCorruptedError(forKey: .id, in: container, debugDescription: "Invalid UUID string")
        }
        id = uuid
        title = try container.decode(String.self, forKey: .title)
        amount = try container.decode(Double.self, forKey: .amount)
        category = try container.decode(ExpenseCategory.self, forKey: .category)
        date = try container.decode(Date.self, forKey: .date)
        comment = try container.decodeIfPresent(String.self, forKey: .comment)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id.uuidString, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(amount, forKey: .amount)
        try container.encode(category, forKey: .category)
        try container.encode(date, forKey: .date)
        try container.encodeIfPresent(comment, forKey: .comment)
    }
}

// MARK: - Firestore Mapping

extension Expense {

    func toFirestoreData() -> [String: Any] {
        var data: [String: Any] = [
            "id": id.uuidString,
            "title": title,
            "amount": amount,
            "category": category.rawValue,
            "date": date.timeIntervalSince1970
        ]
        if let comment {
            data["comment"] = comment
        }
        return data
    }

    static func fromFirestore(id documentID: String, data: [String: Any]) -> Expense? {
        let idString = (data["id"] as? String) ?? documentID
        guard let uuid = UUID(uuidString: idString) else { return nil }
        guard let title = data["title"] as? String else { return nil }
        guard let amount = data["amount"] as? Double else { return nil }
        guard let categoryRaw = data["category"] as? String else { return nil }
        let category = ExpenseCategory(rawValue: categoryRaw) ?? .other

        let date: Date
        if let timestamp = data["date"] as? Double {
            date = Date(timeIntervalSince1970: timestamp)
        } else if let timestamp = data["date"] as? TimeInterval {
            date = Date(timeIntervalSince1970: timestamp)
        } else if let timestamp = data["date"] as? Int {
            date = Date(timeIntervalSince1970: TimeInterval(timestamp))
        } else {
            date = Date()
        }

        let comment = data["comment"] as? String

        return Expense(id: uuid, title: title, amount: amount, category: category, date: date, comment: comment)
    }
}
