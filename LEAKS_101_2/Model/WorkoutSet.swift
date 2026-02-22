//
//  WorkoutSet.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//
import Foundation


struct WorkoutSet: Codable {
    let id: UUID
    let reps: Int
    let weight: Double
    let date: Date
    let highestGrade: StyleGrade?
}
