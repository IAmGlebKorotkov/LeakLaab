//
//  GradeImageView.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//
import UIKit

class GradeImageView: UIImageView {
    
    init(grade: StyleGrade) {
        super.init(image: UIImage(named: grade.rawValue))
        self.contentMode = .scaleAspectFit
        self.translatesAutoresizingMaskIntoConstraints = false
        
        setupPulseAnimation()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func setupPulseAnimation() {

        
        NotificationCenter.default.addObserver(forName: .repCompleted, object: nil, queue: .main) { notification in
            UIView.animate(withDuration: 0.1, animations: {
                self.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
            }) { _ in
                UIView.animate(withDuration: 0.1) {
                    self.transform = .identity
                }
            }
        }
    }
}
extension Notification.Name {
    static let repCompleted = Notification.Name("repCompleted")
}
