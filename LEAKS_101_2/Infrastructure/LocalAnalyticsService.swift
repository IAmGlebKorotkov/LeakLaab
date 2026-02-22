//
//  URLSessionAnalyticsService.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//


import Foundation

final class LocalAnalyticsService : AnalyticsService {
    static let shared = LocalAnalyticsService()
    
    
    private var savedSets: [WorkoutSet] = []
    
    private init() {
        loadFromDisk()
    }
    
    
    func save(set: WorkoutSet, onComplete: @escaping () -> Void) {
        savedSets.append(set)
        saveToDisk()
        onComplete()
    }
    
    func getSavedSets() -> [WorkoutSet] {
        return savedSets
    }
    
    // MARK: - Persistence
    
    private var fileURL: URL {
        let fm = FileManager.default
        let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first!
        return docs.appendingPathComponent("workout_sets.json")
    }
    
    private func loadFromDisk() {
        let url = fileURL
        guard FileManager.default.fileExists(atPath: url.path) else {
            savedSets = []
            return
        }
        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode([WorkoutSet].self, from: data)
            savedSets = decoded
        } catch {
            savedSets = []
            print("AnalyticsService load error: \(error)")
        }
    }
    
    private func saveToDisk() {
        let url = fileURL
        do {
            let data = try JSONEncoder().encode(savedSets)
            try data.write(to: url, options: [.atomic])
        } catch {
            print("AnalyticsService save error: \(error)")
        }
    }
}
