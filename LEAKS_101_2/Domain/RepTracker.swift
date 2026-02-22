//
//  RepTracker.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//


protocol RepTracker {
    func startTracking(onUpdate: @escaping (_ reps: Int, _ xAcc: Double, _ yAcc: Double) -> Void)
    func stopTracking()
}

