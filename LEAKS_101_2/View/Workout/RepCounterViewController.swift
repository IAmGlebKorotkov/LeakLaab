//
//  RepCounterViewController.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//

import UIKit

class RepCounterViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    private let viewModel = RepCounterViewModel()
    
    private let weightTextField = UITextField()
    private let repLabel = UILabel()
    private let historyTableView = UITableView()
    private let toggleButton = UIButton(type: .system)
    
    private var activeAnimationDelegates: [PathAnimationDelegate] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        
        historyTableView.register(WorkoutHistoryCell.self, forCellReuseIdentifier: "WorkoutHistoryCell")
        bindViewModel()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        
        weightTextField.placeholder = "Введите вес гантель (кг)"
        weightTextField.borderStyle = .none
        weightTextField.keyboardType = .decimalPad
        weightTextField.textAlignment = .left
        weightTextField.clearButtonMode = .whileEditing
        weightTextField.returnKeyType = .done
        weightTextField.backgroundColor = .secondarySystemBackground
        weightTextField.layer.cornerRadius = 14
        weightTextField.layer.masksToBounds = false
        weightTextField.layer.shadowColor = UIColor.black.withAlphaComponent(0.1).cgColor
        weightTextField.layer.shadowOpacity = 1
        weightTextField.layer.shadowRadius = 8
        weightTextField.layer.shadowOffset = CGSize(width: 0, height: 4)
        weightTextField.font = .systemFont(ofSize: 18, weight: .semibold)
        weightTextField.textColor = .label
        weightTextField.tintColor = .systemBlue
        
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 48))
        weightTextField.leftView = paddingView
        weightTextField.leftViewMode = .always
        
        let icon = UIImageView(image: UIImage(systemName: "dumbbell"))
        icon.tintColor = .tertiaryLabel
        icon.contentMode = .scaleAspectFit
        icon.frame = CGRect(x: 0, y: 0, width: 28, height: 28)
        let iconContainer = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 48))
        icon.center = iconContainer.center
        iconContainer.addSubview(icon)
        weightTextField.rightView = iconContainer
        weightTextField.rightViewMode = .always
        
        weightTextField.inputAccessoryView = makeKeyboardAccessoryToolbar()
        
        repLabel.font = .systemFont(ofSize: 140, weight: .black)
        repLabel.textColor = .systemBlue
        repLabel.textAlignment = .center
        repLabel.text = "0"
        repLabel.isHidden = true
        
        historyTableView.dataSource = self
        historyTableView.delegate = self
        historyTableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
        historyTableView.tableFooterView = UIView()
        
        toggleButton.setTitle("Начать подход", for: .normal)
        toggleButton.titleLabel?.font = .systemFont(ofSize: 22, weight: .bold)
        toggleButton.backgroundColor = .systemGreen
        toggleButton.setTitleColor(.white, for: .normal)
        toggleButton.layer.cornerRadius = 16
        toggleButton.addTarget(self, action: #selector(toggleTapped), for: .touchUpInside)
        
        [weightTextField, historyTableView, repLabel, toggleButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            weightTextField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            weightTextField.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            weightTextField.widthAnchor.constraint(equalToConstant: 300),
            weightTextField.heightAnchor.constraint(equalToConstant: 48),
            
            historyTableView.topAnchor.constraint(equalTo: weightTextField.bottomAnchor, constant: 20),
            historyTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            historyTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            historyTableView.bottomAnchor.constraint(equalTo: toggleButton.topAnchor, constant: -20),
            
            repLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            repLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            toggleButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -30),
            toggleButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            toggleButton.widthAnchor.constraint(equalToConstant: 250),
            toggleButton.heightAnchor.constraint(equalToConstant: 60)
        ])
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
    
    private func makeKeyboardAccessoryToolbar() -> UIToolbar {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        
        let flexible = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done = UIBarButtonItem(title: "Готово", style: .prominent, target: self, action: #selector(dismissKeyboard))
        toolbar.items = [flexible, done]
        return toolbar
    }
    
    private func bindViewModel() {
        viewModel.currentReps.bind { [weak self] reps in
            self?.repLabel.text = "\(reps)"
        }
        
        viewModel.isTracking.bind { [weak self] isTracking in
            guard let self = self else { return }
            self.repLabel.isHidden = !isTracking
            self.historyTableView.isHidden = isTracking
            self.weightTextField.isHidden = isTracking
            
            let btnTitle = isTracking ? "Остановить подход" : "Начать подход"
            let btnColor = isTracking ? UIColor.systemRed : UIColor.systemGreen
            self.toggleButton.setTitle(btnTitle, for: .normal)
            self.toggleButton.backgroundColor = btnColor
        }
        
        viewModel.workoutHistory.bind { [weak self] _ in
            self?.historyTableView.reloadData()
        }
        
        viewModel.triggerRepAnimation.bind { [weak self] _ in
            self?.animateRepCompletion()
        }
        
        viewModel.milestoneGrade.bind { [weak self] grade in
            guard let grade = grade else { return }
            self?.showGradePopOut(grade: grade)
        }
    }
    
    // MARK: - Animation
    private func animateRepCompletion() {
        let path = UIBezierPath()
        let startPoint = repLabel.layer.position
        path.move(to: startPoint)
        path.addQuadCurve(to: startPoint, controlPoint: CGPoint(x: startPoint.x, y: startPoint.y - 150))
        
        let animation = CAKeyframeAnimation(keyPath: "position")
        animation.path = path.cgPath
        animation.duration = 0.4
        animation.timingFunctions = [CAMediaTimingFunction(name: .easeInEaseOut)]
        
        let delegate = PathAnimationDelegate()
        activeAnimationDelegates.append(delegate)
        
        delegate.onCompletion = { [weak self, weak delegate] in
            guard let self = self else { return }
            
            self.repLabel.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
            UIView.animate(withDuration: 0.2) {
                self.repLabel.transform = .identity
            }
            
            if let delegate = delegate {
                self.activeAnimationDelegates.removeAll { $0 === delegate }
            }
        }
        
        animation.delegate = delegate
        repLabel.layer.add(animation, forKey: "jump")
    }
    
    @objc private func toggleTapped() {
        if viewModel.isTracking.value == false {
            let trimmed = weightTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let weight = Double(trimmed) ?? 0
            guard !trimmed.isEmpty, weight > 0 else {
                indicateInvalidWeight()
                return
            }
        }
        viewModel.toggleTracking(weightText: weightTextField.text)
    }
    
    private func indicateInvalidWeight() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
        
        UIView.animate(withDuration: 0.08, animations: {
            self.weightTextField.layer.borderColor = UIColor.systemRed.cgColor
            self.weightTextField.layer.borderWidth = 2
        })
        
        let shake = CAKeyframeAnimation(keyPath: "transform.translation.x")
        shake.timingFunction = CAMediaTimingFunction(name: .linear)
        shake.duration = 0.35
        shake.values = [-10, 10, -8, 8, -5, 5, 0]
        weightTextField.layer.add(shake, forKey: "shake")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            UIView.animate(withDuration: 0.2) {
                self.weightTextField.layer.borderWidth = 0
            }
        }
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    private func showGradePopOut(grade: StyleGrade) {
        let popOutView = GradeImageView(grade: grade)
        view.addSubview(popOutView)
        
        NSLayoutConstraint.activate([
            popOutView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            popOutView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            popOutView.widthAnchor.constraint(equalToConstant: 300),
            popOutView.heightAnchor.constraint(equalToConstant: 240)
        ])

        popOutView.transform = CGAffineTransform(translationX: 0, y: -30).scaledBy(x: 0.8, y: 0.8)
        popOutView.alpha = 0
        
        UIView.animate(withDuration: 0.35, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 1.2, animations: {
            popOutView.transform = .identity
            popOutView.alpha = 1
        }) { _ in
            UIView.animate(withDuration: 0.5, delay: 1.3, options: .curveEaseIn, animations: {
                popOutView.transform = CGAffineTransform(translationX: 0, y: -40)
                popOutView.alpha = 0
            }) { _ in
                popOutView.removeFromSuperview()
            }
        }
    }
    
    // MARK: - TableView Data Source
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.workoutHistory.value.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "WorkoutHistoryCell", for: indexPath) as? WorkoutHistoryCell else {
            return UITableViewCell()
        }
        
        let set = viewModel.workoutHistory.value[indexPath.row]
        cell.configure(with: set)
        
        return cell
    }
}

