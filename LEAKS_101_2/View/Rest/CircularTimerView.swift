//
//  CircularTimerView.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//

import UIKit

final class CircularTimerView: UIView {
    
    weak var delegate: CircularTimerViewDelegate?
    
    private var secondsRemaining = 0
    private var timer: Timer?
    private let timeLabel = UILabel()
    
    var isRunning: Bool { timer?.isValid == true }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func setupUI() {
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 100
        layer.borderWidth = 8
        layer.borderColor = UIColor.systemBlue.cgColor
        
        timeLabel.font = .systemFont(ofSize: 48, weight: .bold)
        timeLabel.textColor = .label
        timeLabel.textAlignment = .center
        timeLabel.text = "00:00"
        
        addSubview(timeLabel)
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            timeLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            timeLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
    
    func start(seconds: Int) {
        secondsRemaining = seconds
        updateLabel()
        resume()
    }
    
    func pause() {
        timer?.invalidate()
    }
    
    func resume() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }
    
    func stop() {
        timer?.invalidate()
        secondsRemaining = 0
        updateLabel()
    }
    
    private func tick() {
        secondsRemaining -= 1
        updateLabel()
        
        if secondsRemaining <= 0 {
            timer?.invalidate()
            delegate?.timerDidFinish()
        }
    }
    
    private func updateLabel() {
        let mins = secondsRemaining / 60
        let secs = secondsRemaining % 60
        timeLabel.text = String(format: "%02d:%02d", mins, secs)
    }
}
