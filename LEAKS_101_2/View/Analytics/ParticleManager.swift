//
//  ParticleManager.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//

import UIKit


final class ParticleManager {
    
    private var onSpawnParticle: ((CGPoint) -> Void)?
    private var spawnTimer: Timer?
    
    func startSpawning(in rect: CGRect, onSpawn: @escaping (CGPoint) -> Void) {
        self.onSpawnParticle = onSpawn
        
        spawnTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            let randomX = CGFloat.random(in: 20...rect.width - 20)
            let spawnPoint = CGPoint(x: randomX, y: rect.height)
            self?.onSpawnParticle?(spawnPoint)
        }
    }
    
    func stopSpawning() {
        spawnTimer?.invalidate()
        spawnTimer = nil
        onSpawnParticle = nil
    }
    
}
