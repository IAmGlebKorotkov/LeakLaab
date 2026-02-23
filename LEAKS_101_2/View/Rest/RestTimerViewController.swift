//
//  RestTimerViewController.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//


import UIKit

final class RestTimerViewController: UIViewController, CircularTimerViewDelegate {
    
    private let viewModel = RestTimerViewModel()
    
    private let timerView = CircularTimerView()
    private let quoteLabel = UILabel()
    
    private let actionButton = UIButton(type: .system)
    private let stopButton = UIButton(type: .system)
    private let buttonStack = UIStackView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        
        timerView.delegate = self
        
        bindViewModel()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        timerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(timerView)
        
        quoteLabel.font = .italicSystemFont(ofSize: 20)
        quoteLabel.textColor = .secondaryLabel
        quoteLabel.textAlignment = .center
        quoteLabel.numberOfLines = 0
        quoteLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(quoteLabel)
        
        actionButton.titleLabel?.font = .systemFont(ofSize: 20, weight: .bold)
        actionButton.layer.cornerRadius = 16
        actionButton.addTarget(self, action: #selector(actionTapped), for: .touchUpInside)
        
        stopButton.setTitle("Отменить", for: .normal)
        stopButton.titleLabel?.font = .systemFont(ofSize: 20, weight: .bold)
        stopButton.backgroundColor = .systemRed
        stopButton.setTitleColor(.white, for: .normal)
        stopButton.layer.cornerRadius = 16
        stopButton.addTarget(self, action: #selector(stopTapped), for: .touchUpInside)
        
        buttonStack.axis = .horizontal
        buttonStack.spacing = 16
        buttonStack.distribution = .fillEqually
        buttonStack.translatesAutoresizingMaskIntoConstraints = false
        buttonStack.addArrangedSubview(actionButton)
        buttonStack.addArrangedSubview(stopButton)
        view.addSubview(buttonStack)
        
        NSLayoutConstraint.activate([
            timerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            timerView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -60),
            timerView.widthAnchor.constraint(equalToConstant: 220),
            timerView.heightAnchor.constraint(equalToConstant: 220),
            
            quoteLabel.topAnchor.constraint(equalTo: timerView.bottomAnchor, constant: 40),
            quoteLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            quoteLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            buttonStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            buttonStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            buttonStack.widthAnchor.constraint(equalToConstant: 300),
            buttonStack.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    private func bindViewModel() {
        
        viewModel.state.bind { [weak self] state in
            self?.updateUIForState(state)
        }
        
        viewModel.quoteText.bind { [weak self] text in
            guard let self = self else { return }
            UIView.transition(with: self.quoteLabel, duration: 0.5, options: .transitionCrossDissolve, animations: {
                self.quoteLabel.text = text
            }, completion: nil)
        }
        
        viewModel.timerCommand.bind { [weak self] command in
            guard let command = command else { return }
            switch command {
            case .start(let seconds):
                self?.timerView.start(seconds: seconds)
            case .pause:
                self?.timerView.pause()
            case .resume:
                self?.timerView.resume()
            case .stop:
                self?.timerView.stop()
            }
        }
        
        viewModel.triggerAlarm.bind { [weak self] _ in
            UIView.animate(withDuration: 0.2, animations: {
                self?.view.backgroundColor = .systemRed.withAlphaComponent(0.3)
            }) { _ in
                UIView.animate(withDuration: 0.5) {
                    self?.view.backgroundColor = .systemBackground
                }
            }
        }
    }
    
    private func updateUIForState(_ state: TimerState) {
        switch state {
        case .idle:
            actionButton.setTitle("Начать перерыв", for: .normal)
            actionButton.backgroundColor = .systemIndigo
            actionButton.setTitleColor(.white, for: .normal)
            stopButton.isHidden = true
            timerView.layer.borderColor = UIColor.systemBlue.cgColor
            
        case .running:
            actionButton.setTitle("Пауза", for: .normal)
            actionButton.backgroundColor = .systemYellow
            actionButton.setTitleColor(.black, for: .normal)
            stopButton.isHidden = false
            timerView.layer.borderColor = UIColor.systemGreen.cgColor
            
        case .paused:
            actionButton.setTitle("Продолжить", for: .normal)
            actionButton.backgroundColor = .systemBlue
            actionButton.setTitleColor(.white, for: .normal)
            stopButton.isHidden = false
            timerView.layer.borderColor = UIColor.systemGray.cgColor
        }
    }
    
    // MARK: - Actions
    @objc private func actionTapped() {
        viewModel.toggleAction()
    }
    
    @objc private func stopTapped() {
        viewModel.stopAction()
    }
    
    // MARK: - CircularTimerViewDelegate
    func timerDidFinish() {
        viewModel.timerFinished()
    }
}
