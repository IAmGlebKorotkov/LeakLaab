//
//  AlarmService.swift
//  LEAKS_101_2
//
//  Created by dark type on 20.02.2026.
//


import AVFoundation
import AudioToolbox

final class AVAlarmService: NSObject, AVAudioPlayerDelegate, AlarmService {
    
    private var audioPlayer: AVAudioPlayer?

    private var onPlaybackFinished: (() -> Void)?
    
    func playAlarmSound(completion: @escaping () -> Void) {
        self.onPlaybackFinished = completion
        
        AudioServicesPlaySystemSound(1005)
        
        if let assetURL = Bundle.main.url(forResource: "alarm", withExtension: "mp3") {
            do {
                audioPlayer = try AVAudioPlayer(contentsOf: assetURL)
                audioPlayer?.delegate = self
                audioPlayer?.play()
            } catch {
                simulatePlaybackFinish()
            }
        } else {
            simulatePlaybackFinish()
        }
    }
    
    private func simulatePlaybackFinish() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.audioPlayerDidFinishPlaying(self.audioPlayer ?? AVAudioPlayer(), successfully: true)
        }
    }
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        onPlaybackFinished?()
    }
}
