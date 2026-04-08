//
//  FirestoreService.swift
//  ExpenseTracker
//
//  Created by Arthur on 09.02.2026.
//

import Foundation
import FirebaseFirestore

final class FirestoreService {

    static let shared = FirestoreService()

    private let collection: CollectionReference
    private var listener: ListenerRegistration?

    private init() {
        self.collection = Firestore.firestore().collection("expenses")
    }

    func fetchAll() async throws -> [Expense] {
        let snapshot = try await collection.getDocuments()
        return snapshot.documents.compactMap { document in
            Expense.fromFirestore(id: document.documentID, data: document.data())
        }
    }

    func observeAll(onChange: @escaping (Result<[Expense], Error>) -> Void) {
        listener?.remove()
        listener = collection.addSnapshotListener { snapshot, error in
            if let error {
                onChange(.failure(error))
                return
            }

            let expenses = snapshot?.documents.compactMap { document in
                Expense.fromFirestore(id: document.documentID, data: document.data())
            } ?? []
            onChange(.success(expenses))
        }
    }

    func stopObserving() {
        listener?.remove()
        listener = nil
    }

    func add(_ expense: Expense) async throws {
        let document = collection.document(expense.id.uuidString)
        try await document.setData(expense.toFirestoreData(), merge: true)
    }

    func update(_ expense: Expense) async throws {
        let document = collection.document(expense.id.uuidString)
        try await document.setData(expense.toFirestoreData(), merge: true)
    }

    func delete(id: UUID) async throws {
        let document = collection.document(id.uuidString)
        try await document.delete()
    }

    deinit {
        listener?.remove()
    }
}
