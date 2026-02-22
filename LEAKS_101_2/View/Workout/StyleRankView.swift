//
//  StyleRankView.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//

import UIKit

class StyleRankView: UIView {
    private let rankLabel = UILabel()
    
    var onDismiss: (() -> Void)?
    
    init(rankText: String, color: UIColor) {
        super.init(frame: .zero)
        setupView(text: rankText, color: color)
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    private func setupView(text: String, color: UIColor) {
        backgroundColor = color.withAlphaComponent(0.9)
        layer.cornerRadius = 16
        
        rankLabel.text = text
        rankLabel.font = UIFont(name: "Futura-CondensedExtraBold", size: 36) ?? .systemFont(ofSize: 36, weight: .black)
        rankLabel.textColor = .white
        rankLabel.textAlignment = .center
        
        addSubview(rankLabel)
        rankLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            rankLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            rankLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
    
    func animateInAndOut() {
        self.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
        self.alpha = 0
        
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 1, options: .curveEaseOut, animations: {
            self.transform = .identity
            self.alpha = 1
        }) { _ in
            UIView.animate(withDuration: 0.3, delay: 1.5, options: .curveEaseIn, animations: {
                self.transform = CGAffineTransform(translationX: 0, y: -100)
                self.alpha = 0
            }) { _ in
                self.removeFromSuperview()
                self.onDismiss?()
            }
        }
    }
}
