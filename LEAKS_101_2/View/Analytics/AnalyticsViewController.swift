//
//  AnalyticsViewController.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//


import UIKit
import QuartzCore

final class AnalyticsViewController: UIViewController {
    
    private let viewModel = AnalyticsViewModel()
    private let particleManager = ParticleManager()
    
    private let calorieTotalLabel = UILabel()
    private let graphLayer = CAShapeLayer()
    private let glowLayer = CAShapeLayer()
    
    private var displayLink: CADisplayLink?
    private var tickingTimer: Timer?
    
    private var displayCalories = 0
    private var dashPhase: CGFloat = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindViewModel()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.loadData()
        startContinuousAnimations()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        particleManager.stopSpawning()
        
        displayLink?.invalidate()
        displayLink = nil
        
        tickingTimer?.invalidate()
        tickingTimer = nil
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Аналитика тренировок"
        
        calorieTotalLabel.font = .systemFont(ofSize: 60, weight: .heavy)
        calorieTotalLabel.textColor = .systemOrange
        calorieTotalLabel.textAlignment = .center
        calorieTotalLabel.text = "0 ккал"
        
        view.addSubview(calorieTotalLabel)
        calorieTotalLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            calorieTotalLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            calorieTotalLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
        
        setupGraphLayer(glowLayer, isGlow: true)
        setupGraphLayer(graphLayer, isGlow: false)
    }
    
    private func setupGraphLayer(_ layer: CAShapeLayer, isGlow: Bool) {
        layer.strokeColor = isGlow ? UIColor.systemOrange.withAlphaComponent(0.4).cgColor : UIColor.systemRed.cgColor
        layer.fillColor = UIColor.clear.cgColor
        layer.lineWidth = isGlow ? 12.0 : 4.0
        layer.lineCap = .round
        layer.lineJoin = .round
        
        if !isGlow {
            layer.lineDashPattern = [10, 10]
        }
        
        view.layer.addSublayer(layer)
    }
    
    private func bindViewModel() {
        viewModel.dataPoints.bind { [weak self] points in
            self?.drawGraph(with: points)
        }
        
        viewModel.totalCalories.bind { [weak self] targetCalories in
            self?.animateCalorieCount(to: targetCalories)
        }
    }
    
    // MARK: - The Animations & Traps
    
    private func drawGraph(with points: [CGFloat]) {
        guard !points.isEmpty else { return }
        let path = UIBezierPath()
        
        let graphWidth = view.bounds.width - 40
        let graphHeight: CGFloat = 200
        let startY = view.bounds.midY + 100
        let stepX = graphWidth / CGFloat(max(points.count - 1, 1))
        
        let maxPoint = points.max() ?? 1
        let scale = maxPoint > 0 ? graphHeight / maxPoint : 1
        
        for (index, point) in points.enumerated() {
            let x = 20 + CGFloat(index) * stepX
            let y = startY - (point * scale)
            let cgPoint = CGPoint(x: x, y: y)
            
            if index == 0 {
                path.move(to: cgPoint)
            } else {
                path.addLine(to: cgPoint)
            }
        }
        
        let cgPath = path.cgPath
        graphLayer.path = cgPath
        glowLayer.path = cgPath
    }
    
    private func startContinuousAnimations() {
        if displayLink == nil {
            displayLink = CADisplayLink(target: self, selector: #selector(updateMarchingAnts))
            displayLink?.add(to: .main, forMode: .common)
        }
        
        let spawnArea = CGRect(x: 0, y: view.bounds.midY + 100, width: view.bounds.width, height: 50)
        particleManager.startSpawning(in: spawnArea) { [weak self] spawnPoint in
            self?.spawnFloatingFlame(at: spawnPoint)
        }
    }
    
    @objc private func updateMarchingAnts() {
        dashPhase -= 1
        graphLayer.lineDashPhase = dashPhase
    }
    
    private func animateCalorieCount(to target: Int) {
        tickingTimer?.invalidate()
        
        tickingTimer = Timer.scheduledTimer(timeInterval: 0.02, target: self, selector: #selector(tickScore(_:)), userInfo: target, repeats: true)
    }
    
    @objc private func tickScore(_ timer: Timer) {
        guard let target = timer.userInfo as? Int else { return }
        
        if displayCalories < target {
            displayCalories += 1
            calorieTotalLabel.text = "\(displayCalories) kcal"
            
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } else {
            timer.invalidate()
        }
    }
    
    private func spawnFloatingFlame(at point: CGPoint) {
        let flame = UILabel()
        flame.text = "🔥"
        flame.font = .systemFont(ofSize: 20)
        flame.center = point
        flame.alpha = 1.0
        view.addSubview(flame)
        
        UIView.animate(withDuration: 2.0, delay: 0, options: [.curveEaseOut], animations: {
            flame.center.y -= 100
            flame.transform = CGAffineTransform(scaleX: 1.5, y: 1.5).rotated(by: .pi / 4)
            flame.alpha = 0
        }) { _ in
            flame.removeFromSuperview()
        }
    }
    
    deinit {
        print("AnalyticsViewController deinit - Cleaning up!")
        displayLink?.invalidate()
        tickingTimer?.invalidate()
    }
}
