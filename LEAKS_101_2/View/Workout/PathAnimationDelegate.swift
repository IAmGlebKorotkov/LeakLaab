//
//  PathAnimationDelegate.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//

import UIKit

class PathAnimationDelegate: NSObject, CAAnimationDelegate {
    var onCompletion: (() -> Void)?
    
    func animationDidStop(_ anim: CAAnimation, finished flag: Bool) {
        onCompletion?()
    }
}
