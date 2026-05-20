//
//  FlashcardTableViewCell.swift
//  StudySnap
//
//  Created by Priyanka Bhadrappanavar on 4/23/26.
//


import UIKit

class FlashcardTableViewCell: UITableViewCell {
    
    private let cardView = UIView()
    private let qBadge = UILabel()
    private let questionLabel = UILabel()
    private let answerLabel = UILabel()
    private let chevron = UIImageView()
    
    override init(style: UITableViewCell.CellStyle,
                  reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        cardView.backgroundColor = .secondarySystemGroupedBackground
        cardView.layer.cornerRadius = 14
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.06
        cardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        cardView.layer.shadowRadius = 6
        cardView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(cardView)
        
        qBadge.text = "Q"
        qBadge.font = .systemFont(ofSize: 13, weight: .bold)
        qBadge.textColor = .white
        qBadge.textAlignment = .center
        qBadge.backgroundColor = .systemIndigo
        qBadge.layer.cornerRadius = 10
        qBadge.clipsToBounds = true
        qBadge.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(qBadge)
        
        questionLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        questionLabel.textColor = .label
        questionLabel.numberOfLines = 2
        questionLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(questionLabel)
        
        answerLabel.font = .systemFont(ofSize: 13)
        answerLabel.textColor = .secondaryLabel
        answerLabel.numberOfLines = 0
        answerLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(answerLabel)
        
        chevron.image = UIImage(systemName: "chevron.right")
        chevron.tintColor = .systemGray3
        chevron.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(chevron)
        

        NSLayoutConstraint.activate([

            cardView.topAnchor.constraint(
                equalTo: contentView.topAnchor, constant: 6),
            cardView.bottomAnchor.constraint(
                equalTo: contentView.bottomAnchor, constant: -6),
            cardView.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor, constant: -16),
            
            qBadge.leadingAnchor.constraint(
                equalTo: cardView.leadingAnchor, constant: 14),
            qBadge.topAnchor.constraint(
                equalTo: cardView.topAnchor, constant: 14),
            qBadge.widthAnchor.constraint(equalToConstant: 22),
            qBadge.heightAnchor.constraint(equalToConstant: 22),
            
            questionLabel.topAnchor.constraint(
                equalTo: cardView.topAnchor, constant: 12),
            questionLabel.leadingAnchor.constraint(
                equalTo: qBadge.trailingAnchor, constant: 10),
            questionLabel.trailingAnchor.constraint(
                equalTo: chevron.leadingAnchor, constant: -8),
            
            answerLabel.topAnchor.constraint(
                equalTo: questionLabel.bottomAnchor, constant: 4),
            answerLabel.leadingAnchor.constraint(
                equalTo: qBadge.trailingAnchor, constant: 10),
            answerLabel.trailingAnchor.constraint(
                equalTo: chevron.leadingAnchor, constant: -8),
            answerLabel.bottomAnchor.constraint(
                equalTo: cardView.bottomAnchor, constant: -12),
            
            chevron.trailingAnchor.constraint(
                equalTo: cardView.trailingAnchor, constant: -14),
            chevron.centerYAnchor.constraint(
                equalTo: cardView.centerYAnchor),
            chevron.widthAnchor.constraint(equalToConstant: 23),
            chevron.heightAnchor.constraint(equalToConstant: 23)
        ])
    }
    
    func configure(with flashcard: Flashcard) {
        questionLabel.text = flashcard.question
        answerLabel.text = "A: \(flashcard.answer ?? "")"
    }
    
    func configureForPreview(with pair: FlashcardPair, isSelected: Bool) {
        questionLabel.text = pair.question
        answerLabel.text = "A: \(pair.answer)"
        
        if isSelected {
            chevron.image = UIImage(systemName: "checkmark.circle.fill")
            chevron.tintColor = .systemIndigo
        } else {
            chevron.image = UIImage(systemName: "circle")
            chevron.tintColor = .systemGray3
        }
    }
    
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        UIView.animate(withDuration: 0.1) {
            self.contentView.alpha = highlighted ? 0.85 : 1.0
            self.contentView.transform = highlighted
                ? CGAffineTransform(scaleX: 0.98, y: 0.98)
                : .identity
        }
    }
}
