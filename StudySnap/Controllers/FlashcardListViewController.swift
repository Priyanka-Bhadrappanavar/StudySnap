//
//  FlashcardListViewController.swift
//  StudySnap
//
//  Created by Priyanka Bhadrappanavar on 4/9/26.
//

import UIKit

class FlashcardListViewController: UITableViewController {
    
    var deck: Deck!
    var flashcards: [Flashcard] = []
    private var filteredFlashcards: [Flashcard] = []
    private var isSearching: Bool {
        return searchController.isActive &&
               !(searchController.searchBar.text?.isEmpty ?? true)
    }
    private let searchController = UISearchController(
        searchResultsController: nil)
  
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        let refresh = UIRefreshControl()
        refresh.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        tableView.refreshControl = refresh
        setupSearch()
        setupTableView()
    }
    
    private func setupTableView() {
        tableView.register(FlashcardTableViewCell.self,
                           forCellReuseIdentifier: "FlashcardCell")
        tableView.separatorStyle = .none
        tableView.backgroundColor = .systemGroupedBackground
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 80
        tableView.contentInset = UIEdgeInsets(
            top: 8, left: 0, bottom: 80, right: 0)
    }
    
    private func setupSearch() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search cards..."
        navigationItem.searchController = searchController
    }

    
    @objc private func refreshData() {
        loadFlashcards()
        tableView.refreshControl?.endRefreshing()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.isToolbarHidden = false
        loadFlashcards()
    }
    
    private func setupNavigationBar() {
        title = deck.name
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationController?.navigationBar.tintColor = .systemIndigo
        
        let addButton = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addCardTapped)
        )
        let cameraButton = UIBarButtonItem(
            image: UIImage(systemName: "camera.fill"),
            style: .plain,
            target: self,
            action: #selector(cameraTapped)
        )
        navigationItem.rightBarButtonItems = [addButton, cameraButton]
            
        navigationController?.isToolbarHidden = false
        let flexSpace = UIBarButtonItem(
            barButtonSystemItem: .flexibleSpace,
            target: nil, action: nil)

        let studyButton = UIBarButtonItem(
            title: "Study Now",
            style: .plain,
            target: self,
            action: #selector(studyTapped)
        )

        let quizButton = UIBarButtonItem(
            title: "Take Quiz",
            style: .plain,
            target: self,
            action: #selector(quizTapped)
        )
       
        toolbarItems = [flexSpace, studyButton, quizButton, flexSpace]
    }
    
    @objc private func quizTapped() {
        guard flashcards.count >= 4 else {
            let alert = UIAlertController(
                title: "Not Enough Cards",
                message: "Quiz mode needs at least 4 cards. Add more cards to this deck first.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        performSegue(withIdentifier: "showQuiz", sender: nil)
    }
    
    private func loadFlashcards() {
        flashcards = CoreDataService.shared.fetchFlashcards(for: deck)
        tableView.reloadData()
        updateEmptyState()
    }
    
    @objc private func addCardTapped() {
        performSegue(withIdentifier: "showFlashcardEdit", sender: nil)
    }
    
    @objc private func cameraTapped() {
        performSegue(withIdentifier: "showCamera", sender: nil)
    }
    
    @objc private func studyTapped() {
        guard !flashcards.isEmpty else {
            let alert = UIAlertController(
                title: "No Cards Yet",
                message: "Add some flashcards to this deck before studying.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        performSegue(withIdentifier: "showStudy", sender: nil)
    }
    
    override func tableView(_ tableView: UITableView,
                            numberOfRowsInSection section: Int) -> Int {
        return isSearching ? filteredFlashcards.count : flashcards.count
    }
    
    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: "FlashcardCell",
            for: indexPath) as! FlashcardTableViewCell
        
        let card = isSearching
            ? filteredFlashcards[indexPath.row]
            : flashcards[indexPath.row]
        cell.configure(with: card)
        return cell
    }
    
    override func tableView(_ tableView: UITableView,
                            commit editingStyle: UITableViewCell.EditingStyle,
                            forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete else { return }
        CoreDataService.shared.deleteFlashcard(flashcards[indexPath.row])
        flashcards.remove(at: indexPath.row)
        tableView.deleteRows(at: [indexPath], with: .automatic)
        updateEmptyState()
    }
    
    override func tableView(_ tableView: UITableView,
                            didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        performSegue(withIdentifier: "showFlashcardEdit",
                     sender: flashcards[indexPath.row])
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isMovingFromParent {
            navigationController?.isToolbarHidden = true
        }
    }
    
    private func updateEmptyState() {
        if flashcards.isEmpty {
            let emptyLabel = UILabel()
            emptyLabel.text = "No cards yet.\nTap 📷 to scan notes\nor + to add manually"
            emptyLabel.numberOfLines = 0
            emptyLabel.textAlignment = .center
            emptyLabel.textColor = .secondaryLabel
            emptyLabel.font = .systemFont(ofSize: 16)
            tableView.backgroundView = emptyLabel
        } else {
            tableView.backgroundView = nil
        }
        tableView.separatorStyle = flashcards.isEmpty ? .none : .singleLine
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        switch segue.identifier {
            
        case "showFlashcardEdit":
            guard let vc = segue.destination as? FlashcardEditViewController else { return }
            vc.deck = deck
            vc.flashcard = sender as? Flashcard
            
        case "showCamera":
            guard let vc = segue.destination as? CameraViewController else { return }
            vc.deck = deck
            
        case "showStudy":
            guard let vc = segue.destination as? StudyViewController else { return }
            vc.flashcards = flashcards
            vc.deckName = deck.name ?? "Study"
            
        case "showQuiz":
            guard let vc = segue.destination as? QuizViewController else { return }
            vc.flashcards = flashcards.shuffled()
            vc.deckName = deck.name ?? "Quiz"
            
        default:
            break
        }
    }
}

extension FlashcardListViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        guard let query = searchController.searchBar.text else { return }
        filteredFlashcards = flashcards.filter {
            ($0.question?.localizedCaseInsensitiveContains(query) ?? false) ||
            ($0.answer?.localizedCaseInsensitiveContains(query) ?? false)
        }
        tableView.reloadData()
    }
}
