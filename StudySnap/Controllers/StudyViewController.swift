//
//  StudyViewController.swift
//  StudySnap
//
//  Created by Priyanka Bhadrappanavar on 4/9/26.
//

import UIKit

class StudyViewController: UIViewController {
    
    @IBOutlet weak var progressLabel: UILabel!
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var cardLabel: UITextView!
    @IBOutlet weak var prevButton: UIButton!
    @IBOutlet weak var gotItButton: UIButton!
    @IBOutlet weak var stillLearningButton: UIButton!
    
    var flashcards: [Flashcard] = []
    var deckName: String = "Study"
    
    private var currentIndex = 0
    private var isShowingQuestion = true
    private var sessionGotIt = 0
    private var sessionReviewed = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        showCurrentCard()
    }
    
    private func setupUI() {
        title = deckName
        view.backgroundColor = .systemGroupedBackground
        
        cardView.backgroundColor = .systemBackground
        cardView.layer.cornerRadius = 20
        cardView.layer.shadowColor = UIColor.systemIndigo.cgColor
        cardView.layer.shadowOpacity = 0.15
        cardView.layer.shadowOffset = CGSize(width: 0, height: 6)
        cardView.layer.shadowRadius = 16
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.systemIndigo
            .withAlphaComponent(0.2).cgColor
        
        cardLabel.font = .systemFont(ofSize: 20, weight: .medium)
        cardLabel.textAlignment = .center
        cardLabel.textColor = .label
        cardLabel.isEditable = false
        cardLabel.isSelectable = false
        cardLabel.backgroundColor = .clear
        cardLabel.showsVerticalScrollIndicator = false
        
        progressLabel.font = .systemFont(ofSize: 13, weight: .medium)
        progressLabel.textColor = .secondaryLabel
        progressLabel.textAlignment = .center
        
        styleButton(prevButton, title: "← Prev",
                    color: .secondarySystemBackground,
                    textColor: .systemIndigo,
                    bordered: true)
        
        styleButton(gotItButton, title: "Got It",
                    color: .systemGreen,
                    textColor: .white,
                    bordered: false)
        
        styleButton(stillLearningButton, title: "Still Learning",
                    color: .systemRed,
                    textColor: .white,
                    bordered: false)
        
        gotItButton.isHidden = true
        stillLearningButton.isHidden = true
        
        let tap = UITapGestureRecognizer(
            target: self, action: #selector(cardTapped))
        cardView.addGestureRecognizer(tap)
        cardView.isUserInteractionEnabled = true
    }
    
    private func styleButton(_ button: UIButton,
                             title: String,
                             color: UIColor,
                             textColor: UIColor,
                             bordered: Bool) {
        button.configuration = nil
        button.setTitle(title, for: .normal)
        button.backgroundColor = color
        button.setTitleColor(textColor, for: .normal)
        button.setTitleColor(textColor.withAlphaComponent(0.5),
                             for: .disabled)
        button.layer.cornerRadius = 12
        button.titleLabel?.font = .systemFont(ofSize: 15,
                                              weight: .semibold)
        button.clipsToBounds = true
        
        if bordered {
            button.layer.borderWidth = 1.5
            button.layer.borderColor = UIColor.systemIndigo.cgColor
        }
    }
        
    private func showCurrentCard() {
        guard !flashcards.isEmpty else { return }
        guard currentIndex < flashcards.count else {
            showCompletionScreen()
            return
        }
        
        let card = flashcards[currentIndex]
        isShowingQuestion = true
        
        cardLabel.text = card.question
        cardLabel.textColor = .label
        
        cardView.layer.borderColor = UIColor.systemIndigo
            .withAlphaComponent(0.2).cgColor
        
        let mastered = flashcards.filter { $0.isMastered }.count
        let masteryText = mastered > 0 ? " • \(mastered) mastered" : ""
        progressLabel.text = "Card \(currentIndex + 1) of \(flashcards.count)\(masteryText) • Tap to flip"
        
        gotItButton.isHidden = true
        stillLearningButton.isHidden = true
        
        prevButton.isEnabled = currentIndex > 0
        prevButton.alpha = currentIndex > 0 ? 1.0 : 0.4
        
    }
    
    @objc private func cardTapped() {
        guard !flashcards.isEmpty else { return }
        let card = flashcards[currentIndex]
        
        UIView.transition(
            with: cardView,
            duration: 0.4,
            options: .transitionFlipFromRight,
            animations: {
                if self.isShowingQuestion {
                    self.cardLabel.text = card.answer
                    self.cardLabel.textColor = .systemIndigo
                    self.cardView.layer.borderColor =
                        UIColor.systemIndigo.withAlphaComponent(0.6).cgColor
                    self.progressLabel.text =
                        "Card \(self.currentIndex + 1) of \(self.flashcards.count) • How did you do?"
                } else {
                    self.cardLabel.text = card.question
                    self.cardLabel.textColor = .label
                    self.cardView.layer.borderColor =
                        UIColor.systemIndigo.withAlphaComponent(0.2).cgColor
                    self.progressLabel.text =
                        "Card \(self.currentIndex + 1) of \(self.flashcards.count) • Tap to flip"
                }
                self.isShowingQuestion.toggle()
            }
        )
        
        gotItButton.isHidden = isShowingQuestion
        stillLearningButton.isHidden = isShowingQuestion
        
        prevButton.isHidden = !isShowingQuestion
    }
    
    @IBAction func gotItTapped(_ sender: UIButton) {
        sessionReviewed += 1
        sessionGotIt += 1
        CoreDataService.shared.updateFlashcardProgress(
            flashcards[currentIndex], gotIt: true)
        advanceCard()
    }
    
    @IBAction func stillLearningTapped(_ sender: UIButton) {
        sessionReviewed += 1
        CoreDataService.shared.updateFlashcardProgress(
            flashcards[currentIndex], gotIt: false)
        advanceCard()
    }
    
    @IBAction func prevTapped(_ sender: UIButton) {
        guard currentIndex > 0 else { return }
        currentIndex -= 1
        UIView.transition(with: cardView, duration: 0.3,
                          options: .transitionFlipFromLeft,
                          animations: { self.showCurrentCard() })
    }
    
    private func advanceCard() {
        currentIndex += 1
        UIView.transition(with: cardView, duration: 0.3,
                          options: .transitionFlipFromRight,
                          animations: { self.showCurrentCard() })
    }
    
    private func showCompletionScreen() {
        let total = flashcards.count
        let mastered = flashcards.filter { $0.isMastered }.count
        let percentage = total > 0
        ? Int((Double(sessionGotIt) / Double(sessionReviewed)) * 100)
        : 0
        
        var message = """
                Session: \(sessionGotIt)/\(sessionReviewed) correct
                Overall: \(mastered)/\(total) cards mastered
                """
        
        if sessionReviewed > 0 {
            message += "\n\n\(percentage >= 80 ? "🌟 Great job!" : percentage >= 50 ? "💪 Keep going!" : "📚 More practice needed")"
        }
        
        let alert = UIAlertController(
            title: "Session Complete! 🎉",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(
            title: "Study Again", style: .default) { _ in
                self.currentIndex = 0
                self.sessionGotIt = 0
                self.sessionReviewed = 0
                self.showCurrentCard()
            })
        alert.addAction(UIAlertAction(
            title: "Back to Deck", style: .cancel) { _ in
                self.navigationController?.popViewController(animated: true)
            })
        present(alert, animated: true)
    }
}
