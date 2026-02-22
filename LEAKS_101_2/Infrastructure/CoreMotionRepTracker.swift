//
//  CoreMotionRepTracker.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//
import CoreMotion

final class CoreMotionRepTracker: RepTracker {
    private let motionManager = CMMotionManager()
    
    private var repCount = 0
    private var isMovingUp = false
    private let threshold: Double = 0.3
    
    private var updateHandler: ((Int, Double, Double) -> Void)?
    
    func startTracking(onUpdate: @escaping (Int, Double, Double) -> Void) {
        self.updateHandler = onUpdate
        
        self.repCount = 0
        self.isMovingUp = false
        
        guard motionManager.isDeviceMotionAvailable else { return }
        motionManager.deviceMotionUpdateInterval = 0.05
        
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motionData, error in
            guard let self = self, let data = motionData else { return }
            
            let yAcc = data.userAcceleration.y
            let xAcc = data.userAcceleration.x
            
            self.processAcceleration(yAcc)
            self.updateHandler?(self.repCount, xAcc, yAcc)
        }
    }
    
    private func processAcceleration(_ yAcc: Double) {
        if yAcc > threshold && !isMovingUp {
            isMovingUp = true
        } else if yAcc < -threshold && isMovingUp {
            isMovingUp = false
            repCount += 1
        }
    }
    
    func stopTracking() {
        motionManager.stopDeviceMotionUpdates()
    }
}
