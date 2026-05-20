//
//  CoreDataService.swift
//  StudySnap
//
//  Created by Priyanka Bhadrappanavar on 4/8/26.
//

import CoreData
import UIKit

class CoreDataService {
    static let shared = CoreDataService()
    private init() {}
    
    private var context: NSManagedObjectContext {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            fatalError("Could not get AppDelegate")
        }
        return appDelegate.persistentContainer.viewContext
    }
    
    private func saveContext() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            print("CoreData save error: \(error.localizedDescription)")
        }
    }
    
    func createDeck(name: String) -> Deck {
        let deck = Deck(context: context)
        deck.id = UUID()
        deck.name = name
        deck.createdAt = Date()
        saveContext()
        return deck
    }
    
    func fetchAllDecks() -> [Deck] {
        let request: NSFetchRequest<Deck> = Deck.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(key: "createdAt", ascending: false)
        ]
        do {
            return try context.fetch(request)
        } catch {
            print("Fetch decks error: \(error.localizedDescription)")
            return []
        }
    }
    
    func deleteDeck(_ deck: Deck) {
        context.delete(deck)
        saveContext()
    }
    
    func updateDeck(_ deck: Deck, name: String) {
        deck.name = name
        saveContext()
    }

    func createFlashcard(question: String, answer: String, deck: Deck) -> Flashcard {
        let card = Flashcard(context: context)
        card.id = UUID()
        card.question = question
        card.answer = answer
        card.createdAt = Date()
        card.deck = deck
        saveContext()
        return card
    }
    
    func fetchFlashcards(for deck: Deck) -> [Flashcard] {
        let request: NSFetchRequest<Flashcard> = Flashcard.fetchRequest()
        request.predicate = NSPredicate(format: "deck == %@", deck)
        request.sortDescriptors = [
            NSSortDescriptor(key: "createdAt", ascending: true)
        ]
        do {
            return try context.fetch(request)
        } catch {
            print("Fetch flashcards error: \(error.localizedDescription)")
            return []
        }
    }
    
    func deleteFlashcard(_ card: Flashcard) {
        context.delete(card)
        saveContext()
    }
    
    func updateFlashcard(_ card: Flashcard, question: String, answer: String) {
        card.question = question
        card.answer = answer
        saveContext()
    }
    
    func flashcardCount(for deck: Deck) -> Int {
        return fetchFlashcards(for: deck).count
    }
    
    func updateFlashcardProgress(_ card: Flashcard, gotIt: Bool) {
        card.reviewCount += 1
        
        if gotIt {
            card.masteredCount += 1
            card.isMastered = card.masteredCount >= 2
        } else {
            card.masteredCount = max(0, card.masteredCount - 1)
            card.isMastered = false
        }
        saveContext()
    }

    func masteredCount(for deck: Deck) -> Int {
        return fetchFlashcards(for: deck).filter { $0.isMastered }.count
    }

    func resetProgress(for deck: Deck) {
        fetchFlashcards(for: deck).forEach { card in
            card.masteredCount = 0
            card.reviewCount = 0
            card.isMastered = false
        }
        saveContext()
    }
}
