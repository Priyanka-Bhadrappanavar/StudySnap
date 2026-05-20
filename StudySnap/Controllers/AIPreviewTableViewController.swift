//
//  AIPreviewTableViewController.swift
//  StudySnap
//
//  Created by Priyanka Bhadrappanavar on 4/9/26.
//
import UIKit

class AIPreviewViewController: UITableViewController {
    
    var flashcardPairs: [FlashcardPair] = []
    var deck: Deck!
    
    var selectedIndices: Set<Int> = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        setupNavigationBar()
        
        selectedIndices = Set(0..<flashcardPairs.count)
    }
    
    private func setupTableView() {
        tableView.register(FlashcardTableViewCell.self,
                           forCellReuseIdentifier: "PreviewCell")
        tableView.separatorStyle = .none
        tableView.backgroundColor = .systemGroupedBackground
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 100
        tableView.contentInset = UIEdgeInsets(
            top: 8, left: 0, bottom: 80, right: 0)
    }
    
    private func setupNavigationBar() {
        title = "Review Flashcards"
        navigationController?.navigationBar.tintColor = .systemIndigo
        
        let saveButton = UIBarButtonItem(
            title: "Save",
            
            style: .done,
            target: self,
            action: #selector(saveTapped)
        )
        saveButton.tintColor = .systemIndigo
        navigationItem.rightBarButtonItem = saveButton
        
        navigationController?.isToolbarHidden = false
        let flexSpace = UIBarButtonItem(
            barButtonSystemItem: .flexibleSpace,
            target: nil, action: nil)
        let toggleButton = UIBarButtonItem(
            title: "Deselect All",
            style: .plain,
            target: self,
            action: #selector(toggleSelectAll)
        )
        toggleButton.tintColor = .systemIndigo
        toolbarItems = [flexSpace, toggleButton, flexSpace]
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isMovingFromParent {
            navigationController?.isToolbarHidden = true
        }
    }
    
    @objc private func saveTapped() {
        guard !selectedIndices.isEmpty else {
            let alert = UIAlertController(
                title: "No Cards Selected",
                message: "Please select at least one card to save.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        
        for index in selectedIndices {
            let pair = flashcardPairs[index]
            CoreDataService.shared.createFlashcard(
                question: pair.question,
                answer: pair.answer,
                deck: deck
            )
        }
        
        let count = selectedIndices.count
        let alert = UIAlertController(
            title: "Saved!",
            message: "\(count) flashcard\(count == 1 ? "" : "s") added to \"\(deck.name ?? "deck")\".",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Great!", style: .default) { _ in
            let viewControllers = self.navigationController?.viewControllers ?? []
            if let flashcardListVC = viewControllers.first(where: {
                $0 is FlashcardListViewController
            }) {
                self.navigationController?.popToViewController(flashcardListVC, animated: true)
            }
        })
        present(alert, animated: true)
    }

    @objc private func toggleSelectAll() {
        if selectedIndices.count == flashcardPairs.count {
            selectedIndices.removeAll()
            toolbarItems?[1].title = "Select All"
        } else {
            selectedIndices = Set(0..<flashcardPairs.count)
            toolbarItems?[1].title = "Deselect All"
        }
        updateToggleButtonTitle()
        tableView.reloadData()
    }
    
    private func updateToggleButtonTitle() {
        let allSelected = selectedIndices.count == flashcardPairs.count
        let noneSelected = selectedIndices.isEmpty
        
        if allSelected {
            toolbarItems?[1].title = "Deselect All"
        } else {
            toolbarItems?[1].title = "Select All"
        }
    }
    
    override func tableView(_ tableView: UITableView,
                            numberOfRowsInSection section: Int) -> Int {
        return flashcardPairs.count
    }
    
    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
                withIdentifier: "PreviewCell",
                for: indexPath) as! FlashcardTableViewCell
        
        let pair = flashcardPairs[indexPath.row]
            let isSelected = selectedIndices.contains(indexPath.row)
            cell.configureForPreview(with: pair, isSelected: isSelected)
            return cell
        }
    
    override func tableView(_ tableView: UITableView,
                            heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    override func tableView(_ tableView: UITableView,
                            estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
    
    
    
    override func tableView(_ tableView: UITableView,
                            didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        if selectedIndices.contains(indexPath.row) {
            selectedIndices.remove(indexPath.row)
        } else {
            selectedIndices.insert(indexPath.row)
        }
        
        updateToggleButtonTitle()
        tableView.reloadRows(at: [indexPath], with: .automatic)
    }
    
    override func tableView(_ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
        -> UISwipeActionsConfiguration? {
        
        let editAction = UIContextualAction(
            style: .normal,
            title: "Edit"
        ) { [weak self] _, _, completion in
            guard let self = self else { return }
            self.openEditScreen(for: indexPath)
            completion(true)
        }
        editAction.backgroundColor = .systemIndigo
        
        return UISwipeActionsConfiguration(actions: [editAction])
    }
    
    private func openEditScreen(for indexPath: IndexPath) {
        let pair = flashcardPairs[indexPath.row]
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let editVC = storyboard.instantiateViewController(
            withIdentifier: "FlashcardEditViewController"
        ) as? FlashcardEditViewController else { return }
        
        editVC.previewQuestion = pair.question
        editVC.previewAnswer = pair.answer
        editVC.isPreviewMode = true 
        
    
        editVC.onPreviewSave = { [weak self] question, answer in
            guard let self = self else { return }
            self.flashcardPairs[indexPath.row] = FlashcardPair(
                question: question,
                answer: answer
            )
            self.tableView.reloadRows(at: [indexPath], with: .automatic)
        }
        
        navigationController?.pushViewController(editVC, animated: true)
    }

}
