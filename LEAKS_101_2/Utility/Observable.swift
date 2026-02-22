//
//  Observable.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//


class Observable<T> {
    var value: T {
        didSet {
            listeners.forEach { $0(value) }
        }
    }
    
    private var listeners: [((T) -> Void)] = []
    
    init(_ value: T) { self.value = value }
    
    func bind(_ listener: @escaping (T) -> Void) {
        self.listeners.append(listener)
        listener(value)
    }
}
