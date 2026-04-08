//
//  NetworkService.swift
//  ExpenseTracker
//
//  Created by Arthur on 03.02.2026.
//

import Foundation

enum NetworkError: Error {
    case invalidURL
    case decodingFailed
}

final class NetworkService {

    static let shared = NetworkService()
    private init() {}

    func fetchRemoteExpenses() async throws -> [Expense] {
        guard let url = URL(string: "https://jsonplaceholder.typicode.com/posts") else {
            throw NetworkError.invalidURL
        }

        let (data, _) = try await URLSession.shared.data(from: url)

        let posts = try JSONDecoder().decode([PostDTO].self, from: data)

        return posts.prefix(3).map { post in
            Expense(
                id: UUID(),
                title: post.title.capitalized,
                amount: Double.random(in: 5...200),
                category: ExpenseCategory.allCases.randomElement() ?? .other,
                date: Date(),
                comment: post.body
            )
        }
    }
}

private struct PostDTO: Codable {
    let id: Int
    let title: String
    let body: String
}
