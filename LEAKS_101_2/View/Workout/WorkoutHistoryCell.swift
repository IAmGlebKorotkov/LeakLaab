//
//  WorkoutHistoryCell.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//

import UIKit

class WorkoutHistoryCell: UITableViewCell {
    
    private var gradeImageView: GradeImageView?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .subtitle, reuseIdentifier: reuseIdentifier)
        textLabel?.font = .systemFont(ofSize: 18, weight: .bold)
        detailTextLabel?.textColor = .secondaryLabel
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    func configure(with set: WorkoutSet) {
        textLabel?.text = russianRepsString(set.reps)
        detailTextLabel?.text = "\(set.weight) кг"
        
        
        gradeImageView?.removeFromSuperview()
        
        if let grade = set.highestGrade {
            let newGradeView = GradeImageView(grade: grade)
            contentView.addSubview(newGradeView)
            
            NSLayoutConstraint.activate([
                newGradeView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
                newGradeView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
                newGradeView.heightAnchor.constraint(equalToConstant: 40),
                newGradeView.widthAnchor.constraint(equalToConstant: 40)
            ])
            
            self.gradeImageView = newGradeView
        }
    }
}
