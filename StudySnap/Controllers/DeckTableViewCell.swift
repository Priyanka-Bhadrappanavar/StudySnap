//
//  DeckTableViewCell.swift
//  StudySnap
//
//  Created by Priyanka Bhadrappanavar on 4/23/26.
//


import UIKit

class DeckTableViewCell: UITableViewCell {
    
    private let iconContainer = UIView()
    private let iconLabel = UILabel()
    private let deckNameLabel = UILabel()
    private let cardCountLabel = UILabel()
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
        
        let cardView = UIView()
        cardView.backgroundColor = .secondarySystemGroupedBackground
        cardView.layer.cornerRadius = 14
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.06
        cardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        cardView.layer.shadowRadius = 6
        cardView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(cardView)
        
        iconContainer.layer.cornerRadius = 22
        iconContainer.clipsToBounds = true
        iconContainer.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(iconContainer)
        
        iconLabel.font = .systemFont(ofSize: 22)
        iconLabel.textAlignment = .center
        iconLabel.translatesAutoresizingMaskIntoConstraints = false
        iconContainer.addSubview(iconLabel)
        
        deckNameLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        deckNameLabel.textColor = .label
        deckNameLabel.numberOfLines = 1
        deckNameLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(deckNameLabel)
        
        cardCountLabel.font = .systemFont(ofSize: 13)
        cardCountLabel.textColor = .secondaryLabel
        cardCountLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(cardCountLabel)
        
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

            iconContainer.leadingAnchor.constraint(
                equalTo: cardView.leadingAnchor, constant: 14),
            iconContainer.centerYAnchor.constraint(
                equalTo: cardView.centerYAnchor),
            iconContainer.widthAnchor.constraint(equalToConstant: 44),
            iconContainer.heightAnchor.constraint(equalToConstant: 44),
            
            iconLabel.centerXAnchor.constraint(
                equalTo: iconContainer.centerXAnchor),
            iconLabel.centerYAnchor.constraint(
                equalTo: iconContainer.centerYAnchor),
            
            deckNameLabel.topAnchor.constraint(
                equalTo: cardView.topAnchor, constant: 14),
            deckNameLabel.leadingAnchor.constraint(
                equalTo: iconContainer.trailingAnchor, constant: 12),
            deckNameLabel.trailingAnchor.constraint(
                equalTo: chevron.leadingAnchor, constant: -8),
            
            cardCountLabel.topAnchor.constraint(
                equalTo: deckNameLabel.bottomAnchor, constant: 4),
            cardCountLabel.leadingAnchor.constraint(
                equalTo: iconContainer.trailingAnchor, constant: 12),
            cardCountLabel.bottomAnchor.constraint(
                equalTo: cardView.bottomAnchor, constant: -14),
            
            chevron.trailingAnchor.constraint(
                equalTo: cardView.trailingAnchor, constant: -14),
            chevron.centerYAnchor.constraint(
                equalTo: cardView.centerYAnchor),
            chevron.widthAnchor.constraint(equalToConstant: 10),
            chevron.heightAnchor.constraint(equalToConstant: 16)
        ])
    }
    
    func configure(with deck: Deck, cardCount: Int) {
        deckNameLabel.text = deck.name
        
        
        let mastered = CoreDataService.shared.masteredCount(for: deck)
        
        if cardCount == 0 {
            cardCountLabel.text = "No cards yet — tap to add"
        } else if mastered == 0 {
            cardCountLabel.text = "\(cardCount) cards • Not studied yet"
        } else if mastered == cardCount {
            cardCountLabel.text = "All \(cardCount) mastered!"
            cardCountLabel.textColor = .systemGreen
        } else {
            cardCountLabel.text = "\(cardCount) cards • \(mastered)/\(cardCount) mastered"
        }
        
        let (color, emoji) = iconStyle(for: deck.name ?? "")
        iconContainer.backgroundColor = color.withAlphaComponent(0.15)
        iconLabel.text = emoji
    }
    
    private func iconStyle(for name: String) -> (UIColor, String) {
        let colors: [UIColor] = [
            .systemIndigo, .systemBlue, .systemPurple,
            .systemTeal, .systemGreen, .systemOrange
        ]
        let emojis = ["📚", "🧬", "⚗️", "📐", "🌍", "💡",
                      "🧠", "📖", "🔬", "📊", "🏛️", "✏️"]
        
        let hash = abs(name.hashValue)
        let color = colors[hash % colors.count]
        let emoji = emojis[hash % emojis.count]
        return (color, emoji)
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
