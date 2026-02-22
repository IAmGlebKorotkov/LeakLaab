//
//  MainTabBarController.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//

import UIKit

class MainTabBarController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()
        
        tabBar.tintColor = .systemBlue
        tabBar.backgroundColor = .systemBackground
        
        // Tab 1: Rep Counter
        let nav1 = UINavigationController(rootViewController: RepCounterViewController())
        nav1.tabBarItem = UITabBarItem(title: "Тренировка", image: UIImage(systemName: "figure.strengthtraining.traditional"), tag: 0)
        
        // Tab 2: Analytics
        let nav2 = UINavigationController(rootViewController: AnalyticsViewController())
        nav2.tabBarItem = UITabBarItem(title: "Аналитика", image: UIImage(systemName: "flame.fill"), tag: 1)
        
        // Tab 3: Rest Timer
        let nav3 = UINavigationController(rootViewController: RestTimerViewController())
        nav3.tabBarItem = UITabBarItem(title: "Отдых", image: UIImage(systemName: "stopwatch.fill"), tag: 2)
        
        viewControllers = [nav1, nav2, nav3]
    }
}
