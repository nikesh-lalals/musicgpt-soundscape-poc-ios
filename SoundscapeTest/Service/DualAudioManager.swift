//
//  DualAudioManager.swift
//  SoundscapeTest
//
//  Created by Nikesh Shakya on 03/03/2026.
//

import AVFoundation

final class DualAudioManager {
    
    static let shared = DualAudioManager()
    
    private let mainPlayer = AVPlayer()
    private let ambiencePlayer = AVPlayer()
    
    private var timeObserver: Any?
    private var statusObserver: NSKeyValueObservation?
    private var itemObserver: NSKeyValueObservation?
    
    private(set) var playlist: [Song] = []
    private(set) var index: Int = 0
    
    var currentSong: Song? {
        guard playlist.indices.contains(index) else { return nil }
        return playlist[index]
    }
    
    private(set) var ambienceEnabled = false
    
    var storedAmbienceVolume: Float = 0.4 {
        didSet {
            ambiencePlayer.volume = storedAmbienceVolume
        }
    }
    
    private init() {
        observePlayerState()
        observeEnd()
    }
}

extension DualAudioManager {
    
    func load(_ songs: [Song]) {
        playlist = songs
        index = 0
        prepare()
    }
    
    func play() { mainPlayer.play() }
    func pause() { mainPlayer.pause() }
    
    func playNext() {
        guard index + 1 < playlist.count else { return }
        index += 1
        prepare()
        play()
    }
    
    func playPrevious() {
        guard index - 1 >= 0 else { return }
        index -= 1
        prepare()
        play()
    }
    
    func seek(to seconds: Double) {
        let time = CMTime(seconds: seconds, preferredTimescale: 600)
        mainPlayer.seek(to: time,
                        toleranceBefore: .zero,
                        toleranceAfter: .zero)
    }
    
    private func prepare() {
        guard let song = currentSong else { return }
        
        let item = AVPlayerItem(url: song.audioURL)
        observeItem(item)
        mainPlayer.replaceCurrentItem(with: item)
    }
}

private extension DualAudioManager {
    
    func observeItem(_ item: AVPlayerItem) {
        itemObserver = item.observe(\.status, options: [.new]) { item, _ in
            if item.status == .readyToPlay {
                print("Ready to play")
            }
        }
    }
}

private extension DualAudioManager {
    
    func observePlayerState() {
        
        statusObserver = mainPlayer.observe(
            \.timeControlStatus,
            options: [.new]
        ) { [weak self] player, _ in
            
            guard let self else { return }
            
            self.syncAmbience(status: player.timeControlStatus)
            
            if let song = self.currentSong,
               let item = player.currentItem {
                
                let duration = item.duration.isNumeric
                ? CMTimeGetSeconds(item.duration)
                : song.duration
                
                let elapsed = CMTimeGetSeconds(player.currentTime())
                
                MusicService.shared.updateNowPlaying(
                    song: song,
                    duration: duration,
                    elapsed: elapsed,
                    isPlaying: player.timeControlStatus == .playing
                )
            }
        }
        
        timeObserver = mainPlayer.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 1, preferredTimescale: 1),
            queue: .main
        ) { [weak self] time in
            
            guard let self,
                  let song = self.currentSong,
                  let item = self.mainPlayer.currentItem else { return }
            
            let duration = item.duration.isNumeric
            ? CMTimeGetSeconds(item.duration)
            : song.duration
            
            MusicService.shared.updateNowPlaying(
                song: song,
                duration: duration,
                elapsed: CMTimeGetSeconds(time),
                isPlaying: self.mainPlayer.timeControlStatus == .playing
            )
        }
    }
    
    func syncAmbience(status: AVPlayer.TimeControlStatus) {
        guard ambienceEnabled else { return }
        
        switch status {
        case .playing:
            ambiencePlayer.play()
        default:
            ambiencePlayer.pause()
        }
    }
}

private extension DualAudioManager {
    
    func observeEnd() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(finished),
            name: .AVPlayerItemDidPlayToEndTime,
            object: nil
        )
    }
    
    @objc func finished(_ notification: Notification) {
        guard let item = notification.object as? AVPlayerItem,
              item == mainPlayer.currentItem else { return }
        
        playNext()
    }
}

extension DualAudioManager {
    
    func configureAmbience(localFileName: String) {
        guard let url = AmbienceFileManager.shared.url(for: localFileName) else {
            print("Ambience file not found")
            return
        }
        
        let item = AVPlayerItem(url: url)
        ambiencePlayer.replaceCurrentItem(with: item)
        ambiencePlayer.actionAtItemEnd = .none
        ambiencePlayer.volume = storedAmbienceVolume
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(loopAmbience),
            name: .AVPlayerItemDidPlayToEndTime,
            object: item
        )
    }
    
    @objc private func loopAmbience() {
        ambiencePlayer.seek(to: .zero)
        ambiencePlayer.play()
    }
    
    func setAmbience(_ enabled: Bool) {
        ambienceEnabled = enabled
        if enabled && mainPlayer.rate > 0 { ambiencePlayer.play() } else { ambiencePlayer.pause() }
    }
}
