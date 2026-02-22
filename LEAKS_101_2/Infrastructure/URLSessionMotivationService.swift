//
//  MotivationService.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//

import Foundation

final class URLSessionMotivationService: MotivationService {
    
    private struct ZenQuote: Decodable {
        let q: String
        let a: String
        let h: String
    }
    
    func fetchQuote() async -> String {
        guard let url = URL(string: "https://zenquotes.io/api/random") else {
            return "Продолжай в том же духе!"
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let quotes = try JSONDecoder().decode([ZenQuote].self, from: data)
            
            if let first = quotes.first {
                return "\"\(first.q)\" — \(first.a)"
            }
        } catch {
            print("Failed to fetch quote: \(error)")
        }
        
        return "Продолжай в том же духе!"
    }
}
