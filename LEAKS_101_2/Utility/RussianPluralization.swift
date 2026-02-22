//
//  RussianPluralization.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//

import Foundation

func russianRepsString(_ n: Int) -> String {
    let absN = abs(n)
    let mod10 = absN % 10
    let mod100 = absN % 100
    
    let word: String
    if mod10 == 1 && mod100 != 11 {
        word = "повтор"
    } else if (2...4).contains(mod10) && !(12...14).contains(mod100) {
        word = "повтора"
    } else {
        word = "повторов"
    }
    return "\(n) \(word)"
}

