//
//  MusicService.swift
//  SoundscapeTest
//
//  Created by Nikesh Shakya on 03/03/2026.
//

import AVFoundation
import MediaPlayer

final class MusicService {
    
    static let shared = MusicService()
    private init() {}
    
    func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback,
                                 mode: .default,
                                 options: [.allowBluetooth, .allowAirPlay])
        try? session.setActive(true)
    }
    
    func setupRemoteCommands(manager: DualAudioManager) {
        let commandCenter = MPRemoteCommandCenter.shared()
        
        commandCenter.playCommand.addTarget { _ in
            manager.play()
            return .success
        }
        
        commandCenter.pauseCommand.addTarget { _ in
            manager.pause()
            return .success
        }
        
        commandCenter.nextTrackCommand.addTarget { _ in
            manager.playNext()
            return .success
        }
        
        commandCenter.previousTrackCommand.addTarget { _ in
            manager.playPrevious()
            return .success
        }
    }
    
    func updateNowPlaying(song: Song,
                          duration: Double,
                          elapsed: Double,
                          isPlaying: Bool) {
        
        MPNowPlayingInfoCenter.default().nowPlayingInfo = [
            MPMediaItemPropertyTitle: song.title,
            MPMediaItemPropertyArtist: song.artistName,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: elapsed,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0
        ]
    }
}
