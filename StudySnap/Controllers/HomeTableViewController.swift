//
//  HomeTableViewController.swift
//  StudySnap
//
//  Created by Priyanka Bhadrappanavar on 4/8/26.
//

import UIKit

class HomeViewController: UITableViewController {
    
    var decks: [Deck] = []
    
    private let searchController = UISearchController(searchResultsController: nil)
    private var filteredDecks: [Deck] = []
    private var isSearching: Bool {
        return searchController.isActive &&
               !(searchController.searchBar.text?.isEmpty ?? true)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        let refresh = UIRefreshControl()
        refresh.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        tableView.refreshControl = refresh
        setupTableView()
    }

    private func setupTableView() {
        tableView.register(DeckTableViewCell.self,
                           forCellReuseIdentifier: "DeckCell")
        tableView.separatorStyle = .none
        tableView.backgroundColor = .systemGroupedBackground
        tableView.rowHeight = 80
        tableView.contentInset = UIEdgeInsets(
            top: 8, left: 0, bottom: 8, right: 0)
    }
    
    @objc private func refreshData() {
        loadDecks()
        tableView.refreshControl?.endRefreshing()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadDecks()
    }
    
    private func setupNavigationBar() {
        title = "StudySnap 📚"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationController?.navigationBar.tintColor = .systemIndigo
        
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search decks..."
        navigationItem.searchController = searchController
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addDeckTapped)
        )
    }
    
    private func loadDecks() {
        decks = CoreDataService.shared.fetchAllDecks()
        tableView.reloadData()
        updateEmptyState()
    }
    
    @objc private func addDeckTapped() {
        let alert = UIAlertController(
            title: "New Deck",
            message: "What subject is this deck for?",
            preferredStyle: .alert
        )
        alert.addTextField { textField in
            textField.placeholder = "e.g. Biology Chapter 3"
            textField.autocapitalizationType = .sentences
        }
        alert.addAction(UIAlertAction(title: "Create", style: .default) { _ in
            guard let name = alert.textFields?.first?.text,
                  !name.trimmingCharacters(in: .whitespaces).isEmpty else { return }
            CoreDataService.shared.createDeck(name: name)
            self.loadDecks()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
    
    override func tableView(_ tableView: UITableView,
                            numberOfRowsInSection section: Int) -> Int {
        return isSearching ? filteredDecks.count : decks.count
    }
    
    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: "DeckCell",
            for: indexPath) as! DeckTableViewCell
        
        let deck = isSearching
            ? filteredDecks[indexPath.row]
            : decks[indexPath.row]
        let count = CoreDataService.shared.flashcardCount(for: deck)
        cell.configure(with: deck, cardCount: count)
        return cell
    }
    
    private func updateEmptyState() {
        if decks.isEmpty {
            let emptyLabel = UILabel()
            emptyLabel.text = "No decks yet.\nTap + to create your first deck"
            emptyLabel.numberOfLines = 0
            emptyLabel.textAlignment = .center
            emptyLabel.textColor = .secondaryLabel
            emptyLabel.font = .systemFont(ofSize: 16)
            tableView.backgroundView = emptyLabel
        } else {
            tableView.backgroundView = nil
        }
        tableView.separatorStyle = decks.isEmpty ? .none : .singleLine
    }
    
    override func tableView(_ tableView: UITableView,
                            trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
                            -> UISwipeActionsConfiguration? {
        
        let deck = decks[indexPath.row]
        let deleteAction = UIContextualAction(
            style: .destructive,
            title: "Delete"
        ) { _, _, completion in
            let alert = UIAlertController(
                title: "Delete \"\(deck.name ?? "Deck")\"?",
                message: "This will delete all flashcards in this deck.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "Delete",
                                           style: .destructive) { _ in
                CoreDataService.shared.deleteDeck(deck)
                self.decks.remove(at: indexPath.row)
                tableView.deleteRows(at: [indexPath], with: .automatic)
                self.updateEmptyState()
            })
            alert.addAction(UIAlertAction(title: "Cancel",
                                           style: .cancel))
            self.present(alert, animated: true)
            completion(true)
        }
        deleteAction.backgroundColor = .systemRed
        
        let editAction = UIContextualAction(
            style: .normal,
            title: "Rename"
        ) { _, _, completion in
            let alert = UIAlertController(
                title: "Rename Deck",
                message: nil,
                preferredStyle: .alert
            )
            alert.addTextField { textField in
                textField.text = deck.name
                textField.selectAll(nil)
            }
            alert.addAction(UIAlertAction(title: "Save",
                                           style: .default) { _ in
                guard let name = alert.textFields?.first?.text,
                      !name.trimmingCharacters(in: .whitespaces).isEmpty
                else { return }
                CoreDataService.shared.updateDeck(deck, name: name)
                self.loadDecks()
            })
            alert.addAction(UIAlertAction(title: "Cancel",
                                           style: .cancel))
            self.present(alert, animated: true)
            completion(true)
        }
        editAction.backgroundColor = .systemIndigo
        
        return UISwipeActionsConfiguration(
            actions: [deleteAction, editAction]
        )
    }
    
    override func tableView(_ tableView: UITableView,
                            didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let deck = isSearching ? filteredDecks[indexPath.row] : decks[indexPath.row]
        performSegue(withIdentifier: "showFlashcardList", sender: deck)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showFlashcardList",
           let destination = segue.destination as? FlashcardListViewController,
           let deck = sender as? Deck {
            destination.deck = deck
        }
    }
}

extension HomeViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        guard let query = searchController.searchBar.text else { return }
        filteredDecks = decks.filter {
            $0.name?.localizedCaseInsensitiveContains(query) ?? false
        }
        tableView.reloadData()
    }
}
