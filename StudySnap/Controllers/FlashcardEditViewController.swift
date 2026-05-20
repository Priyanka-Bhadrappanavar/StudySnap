//
//  FlashcardEditViewController.swift
//  StudySnap
//
//  Created by Priyanka Bhadrappanavar on 4/9/26.
//

import UIKit

class FlashcardEditViewController: UIViewController {
    
    @IBOutlet weak var questionTextView: UITextView!
    @IBOutlet weak var answerTextView: UITextView!
    
    var deck: Deck!
    var flashcard: Flashcard?
    var previewQuestion: String?
    var previewAnswer: String?
    var isPreviewMode = false
    var onPreviewSave: ((String, String) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNavigationBar()
        populateIfEditing()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        styleTextView(questionTextView)
        styleTextView(answerTextView)
   
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    private func styleTextView(_ textView: UITextView) {
        textView.layer.borderWidth = 1.5
        textView.layer.borderColor = UIColor.systemIndigo
            .withAlphaComponent(0.3).cgColor
        textView.layer.cornerRadius = 12
        textView.font = .systemFont(ofSize: 16)
        textView.textColor = .label
        textView.backgroundColor = .secondarySystemGroupedBackground
        textView.textContainerInset = UIEdgeInsets(
            top: 12, left: 10, bottom: 12, right: 10)
        textView.delegate = self
    }
    
    private func setupNavigationBar() {
        title = flashcard == nil ? "New Card" : "Edit Card"
        navigationController?.navigationBar.tintColor = .systemIndigo
        
        let saveButton = UIBarButtonItem(
            title: "Save",
            style: .done,
            target: self,
            action: #selector(saveTapped)
        )
        saveButton.tintColor = .systemIndigo
        navigationItem.rightBarButtonItem = saveButton
        
        let cancelButton = UIBarButtonItem(
            title: "Cancel",
            style: .plain,
            target: self,
            action: #selector(cancelTapped)
        )
        cancelButton.tintColor = .systemIndigo
        navigationItem.leftBarButtonItem = cancelButton
    }
    
    private func populateIfEditing() {
        if isPreviewMode {
            questionTextView.text = previewQuestion
            answerTextView.text = previewAnswer
            title = "Edit Card"
            return
        }
        guard let card = flashcard else { return }
        questionTextView.text = card.question
        answerTextView.text = card.answer
    }
    
    private func validateInputs() -> Bool {
        let question = questionTextView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let answer = answerTextView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !question.isEmpty else {
            showError("Please enter a question.")
            return false
        }
        guard !answer.isEmpty else {
            showError("Please enter an answer.")
            return false
        }
        return true
    }
    
    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Missing Info",
                                      message: message,
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
        
    @objc private func saveTapped() {
        guard validateInputs() else { return }
        
        let question = questionTextView.text
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let answer = answerTextView.text
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        if isPreviewMode {
            onPreviewSave?(question, answer)
            navigationController?.popViewController(animated: true)
            return
        }
        
        if let existingCard = flashcard {
            CoreDataService.shared.updateFlashcard(existingCard,
                                                   question: question,
                                                   answer: answer)
        } else {
            CoreDataService.shared.createFlashcard(question: question,
                                                   answer: answer,
                                                   deck: deck)
        }
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func cancelTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
}

extension FlashcardEditViewController: UITextViewDelegate {
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        UIView.animate(withDuration: 0.2) {
            textView.layer.borderColor = UIColor.systemIndigo.cgColor
            textView.layer.borderWidth = 2
        }
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        UIView.animate(withDuration: 0.2) {
            textView.layer.borderColor = UIColor.systemIndigo
                .withAlphaComponent(0.3).cgColor
            textView.layer.borderWidth = 1.5
        }
    }
}
