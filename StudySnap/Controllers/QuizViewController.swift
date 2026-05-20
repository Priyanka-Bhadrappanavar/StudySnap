//
//  QuizViewController.swift
//  StudySnap
//
//  Created by Priyanka Bhadrappanavar on 4/24/26.
//

import UIKit

class QuizViewController: UIViewController {
    
    @IBOutlet weak var progressLabel: UILabel!
    @IBOutlet weak var scoreLabel: UILabel!
    @IBOutlet weak var progressView: UIProgressView!
    @IBOutlet weak var questionLabel: UILabel!
    @IBOutlet weak var optionAButton: UIButton!
    @IBOutlet weak var optionBButton: UIButton!
    @IBOutlet weak var optionCButton: UIButton!
    @IBOutlet weak var optionDButton: UIButton!
    @IBOutlet weak var feedbackLabel: UILabel!
    
    
    var flashcards: [Flashcard] = []
    var deckName: String = ""
    
    private var currentIndex = 0
    private var score = 0
    private var correctAnswerIndex = 0
    private var optionButtons: [UIButton] = []
    private var answered = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        optionButtons = [optionAButton, optionBButton,
                         optionCButton, optionDButton]
        setupUI()
        loadQuestion()
    }
    
    private func setupUI() {
        title = "Quiz"
        view.backgroundColor = .systemGroupedBackground
        
        progressView.progressTintColor = .systemIndigo
        progressView.trackTintColor = .systemGray5
        progressView.layer.cornerRadius = 3
        progressView.clipsToBounds = true
        
        questionLabel.font = .systemFont(ofSize: 20, weight: .semibold)
        questionLabel.textColor = .label
        questionLabel.numberOfLines = 0
        questionLabel.textAlignment = .center
        
        scoreLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        scoreLabel.textColor = .systemIndigo

        progressLabel.font = .systemFont(ofSize: 14)
        progressLabel.textColor = .secondaryLabel
        
        optionButtons.enumerated().forEach { index, button in
            styleOptionButton(button, prefix: ["A", "B", "C", "D"][index])
        }
        
        feedbackLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        feedbackLabel.textAlignment = .center
        feedbackLabel.isHidden = true
    }
    
    private func styleOptionButton(_ button: UIButton, prefix: String) {
        button.configuration = nil
        button.backgroundColor = .secondarySystemGroupedBackground
        button.setTitleColor(.label, for: .normal)
        button.layer.cornerRadius = 12
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.systemGray4.cgColor
        button.titleLabel?.font = .systemFont(ofSize: 15)
        button.titleLabel?.numberOfLines = 0
        button.titleLabel?.lineBreakMode = .byWordWrapping
        button.contentHorizontalAlignment = .left
        button.contentEdgeInsets = UIEdgeInsets(
            top: 12, left: 16, bottom: 12, right: 16)
        button.clipsToBounds = true
        button.tag = ["A","B","C","D"].firstIndex(of: prefix) ?? 0
    }
    
    private func loadQuestion() {
        guard currentIndex < flashcards.count else {
            showCompletion()
            return
        }
        
        answered = false
        feedbackLabel.isHidden = true
        
        let currentCard = flashcards[currentIndex]
        
        let progress = Float(currentIndex) / Float(flashcards.count)
        progressView.setProgress(progress, animated: true)
        progressLabel.text = "Question \(currentIndex + 1) of \(flashcards.count)"
        scoreLabel.text = "Score: \(score)/\(flashcards.count)"
        
        questionLabel.text = currentCard.question
        
        generateOptions(for: currentCard)
    }
    
    private func generateOptions(for card: Flashcard) {
        var otherCards = flashcards.filter { $0 != card }
        otherCards.shuffle()
        let wrongCards = Array(otherCards.prefix(3))
        
        var options = wrongCards.map { $0.answer ?? "" }
        
        correctAnswerIndex = Int.random(in: 0...3)
        options.insert(card.answer ?? "", at: correctAnswerIndex)
        
        let prefixes = ["A", "B", "C", "D"]
        optionButtons.enumerated().forEach { index, button in
            let title = "\(prefixes[index]).  \(options[index])"
            button.setTitle(title, for: .normal)
            
            button.backgroundColor = .secondarySystemGroupedBackground
            button.setTitleColor(.label, for: .normal)
            button.layer.borderColor = UIColor.systemGray4.cgColor
            button.isEnabled = true
        }
    }
    
    @IBAction func optionTapped(_ sender: UIButton){
        
        guard !answered else { return }
        answered = true
        
        let selectedIndex = sender.tag
        let isCorrect = selectedIndex == correctAnswerIndex
        
        if isCorrect { score += 1 }
        
        CoreDataService.shared.updateFlashcardProgress(
            flashcards[currentIndex], gotIt: isCorrect)
        
        showAnswerFeedback(selectedIndex: selectedIndex,
                           isCorrect: isCorrect)
    }
    
    private func showAnswerFeedback(selectedIndex: Int,
                                    isCorrect: Bool) {
        optionButtons.forEach { $0.isEnabled = false }
        
        optionButtons[correctAnswerIndex].backgroundColor = .systemGreen
        optionButtons[correctAnswerIndex].setTitleColor(.white, for: .normal)
        optionButtons[correctAnswerIndex].layer.borderColor =
        UIColor.systemGreen.cgColor
        
        if !isCorrect {
            optionButtons[selectedIndex].backgroundColor = .systemRed
            optionButtons[selectedIndex].setTitleColor(.white, for: .normal)
            optionButtons[selectedIndex].layer.borderColor =
            UIColor.systemRed.cgColor
        }
        
        feedbackLabel.isHidden = false
        feedbackLabel.text = isCorrect ? "Correct!" : " Incorrect"
        feedbackLabel.textColor = isCorrect ? .systemGreen : .systemRed
        
        scoreLabel.text = "Score: \(score)/\(flashcards.count)"
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.currentIndex += 1
            
            let progress = Float(self.currentIndex) /
            Float(self.flashcards.count)
            self.progressView.setProgress(progress, animated: true)
            
            self.loadQuestion()
        }
    }
    
    private func showCompletion() {
        let percentage = flashcards.count > 0
        ? Int((Double(score) / Double(flashcards.count)) * 100)
        : 0
        
        let emoji: String
        let message: String
        
        switch percentage {
        case 80...100:
            emoji = "🌟"
            message = "Excellent work!"
        case 60...79:
            emoji = "💪"
            message = "Good job! Keep practicing."
        case 40...59:
            emoji = "📚"
            message = "Keep studying!"
        default:
            emoji = "🔄"
            message = "Review your cards and try again."
        }
        
        let alert = UIAlertController(
            title: "\(emoji) Quiz Complete!",
            message: """
                    Score: \(score)/\(flashcards.count)
                    Accuracy: \(percentage)%
                    
                    \(message)
                    """,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(
            title: "Try Again", style: .default) { _ in
                self.currentIndex = 0
                self.score = 0
                self.flashcards.shuffle()
                self.loadQuestion()
            })
        
        alert.addAction(UIAlertAction(
            title: "Back to Deck", style: .cancel) { _ in
                self.navigationController?.popViewController(animated: true)
            })
        
        present(alert, animated: true)
    }
}
