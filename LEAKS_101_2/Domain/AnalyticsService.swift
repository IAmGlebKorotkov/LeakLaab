//
//  AnalyticsService.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//

protocol AnalyticsService{
    func save(set: WorkoutSet, onComplete: @escaping () -> Void)
    func getSavedSets() -> [WorkoutSet]
}


