//
//  RepCounterViewModel.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//

import UIKit

class RepCounterViewModel {
    private let repTracker: RepTracker
    private let analytics: AnalyticsService
    
    let isTracking = Observable<Bool>(false)
    let currentReps = Observable<Int>(0)
    let workoutHistory = Observable<[WorkoutSet]>([])
    let triggerRepAnimation = Observable<Void>(())
    let milestoneGrade = Observable<StyleGrade?>(nil)
    
    private var highestSessionGrade: StyleGrade?
    
    init(repTracker: RepTracker = CoreMotionRepTracker(), analytics: LocalAnalyticsService = .shared) {
        self.repTracker = repTracker
        self.analytics = analytics
        self.loadHistory()
    }
    
    func toggleTracking(weightText: String?) {
        let weight = Double(weightText ?? "0") ?? 0.0
        if isTracking.value == false && weight <= 0 {
            return
        }
        
        if isTracking.value == false {
            currentReps.value = 0
            highestSessionGrade = nil
            isTracking.value = true
            
            repTracker.startTracking { [weak self] reps, _, _ in
                guard let self = self else { return }
                if reps > self.currentReps.value {
                    self.currentReps.value = reps
                    self.triggerRepAnimation.value = ()
                    NotificationCenter.default.post(name: .repCompleted, object: nil)
                    self.checkGrade(for: reps)
                }
            }
        } else {
            repTracker.stopTracking()
            
            let finishedReps = currentReps.value
            let finishedGrade = highestSessionGrade
            highestSessionGrade = nil
            
            isTracking.value = false
            
            currentReps.value = 0
            
            let newSet = WorkoutSet(id: UUID(), reps: finishedReps, weight: weight, date: Date(), highestGrade: finishedGrade)
            analytics.save(set: newSet) { [weak self] in
                self?.loadHistory()
            }
        }
    }
    
    private func checkGrade(for reps: Int) {
        if let newGrade = StyleGrade.grade(for: reps), newGrade != highestSessionGrade {
            highestSessionGrade = newGrade
            milestoneGrade.value = newGrade
        }
    }
    
    private func loadHistory() {
        workoutHistory.value = analytics.getSavedSets().reversed()
    }
}

