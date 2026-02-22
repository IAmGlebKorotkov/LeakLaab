//
//  AnalyticsViewModel.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//

import Foundation

final class AnalyticsViewModel {
    let dataPoints = Observable<[CGFloat]>([])
    let totalCalories = Observable<Int>(0)
    
    func loadData() {
        let sets = LocalAnalyticsService.shared.getSavedSets()
        
        var currentTotal = 0
        var points: [CGFloat] = []
        
        for set in sets {
            let burn = Int(Double(set.reps) * set.weight * 0.15)
            currentTotal += burn
            points.append(CGFloat(burn))
        }
        
        if points.isEmpty { points = [0] }
        
        self.dataPoints.value = points
        self.totalCalories.value = currentTotal
    }
}
