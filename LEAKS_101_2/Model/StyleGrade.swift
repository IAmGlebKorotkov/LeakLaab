//
//  StyleGrade.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//


enum StyleGrade: String, Codable {
    case d = "D_Grade"
    case c = "C_Grade"
    case b = "B_Grade"
    case a = "A_Grade"
    case s = "S_Grade"
    case ss = "SS_Grade"
    case sss = "SSS_Grade"
    
    static func grade(for reps: Int) -> StyleGrade? {
        switch reps {
        case 10..<20: return .d
        case 20..<30: return .c
        case 30..<40: return .b
        case 40..<50: return .a
        case 50..<60: return .s
        case 60..<70: return .ss
        case 70...: return .sss
        default: return nil
        }
    }
}