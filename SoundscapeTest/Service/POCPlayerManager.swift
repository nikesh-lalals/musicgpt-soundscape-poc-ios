//
//  POCPlayerManager.swift
//  SoundscapeTest
//
//  Created by Nikesh Shakya on 03/03/2026.
//

import AVFoundation
import MediaPlayer

final class POCPlayerManager {

    static let shared = POCPlayerManager()

    private(set) var currentPlayer: AVPlayer?
    private var nextPlayer: AVPlayer?
    private var ambiencePlayer: AVPlayer?
    

    private var playlist: [URL] = []
    private var index = 0

    private init() {
        configureAudioSession()
    }
}

private extension POCPlayerManager {

    func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback,
                                 mode: .default,
                                 options: [.allowBluetooth, .allowAirPlay])
        try? session.setActive(true)
    }
}

extension POCPlayerManager {

    func load(urls: [URL]) {
        playlist = urls
        index = 0
        prepareCurrent()
    }

    private func prepareCurrent() {
        
        // 1️⃣ Stop old player completely
        currentPlayer?.pause()
        currentPlayer?.replaceCurrentItem(with: nil)
        
        // 2️⃣ Create new player
        guard playlist.indices.contains(index) else { return }
        
        let player = AVPlayer(url: playlist[index])
        currentPlayer = player
    }
}

extension POCPlayerManager {

    func play() {
        currentPlayer?.play()
    }

    func pause() {
        currentPlayer?.pause()
    }

    func next() {
        guard index + 1 < playlist.count else { return }
        index += 1
        prepareCurrent()
        play()
    }

    func previous() {
        guard index - 1 >= 0 else { return }
        index -= 1
        prepareCurrent()
        play()
    }
}

extension POCPlayerManager {

    func crossfadeToNext(duration: TimeInterval = 3.0) {

        guard index + 1 < playlist.count else { return }

        let nextURL = playlist[index + 1]
        nextPlayer = AVPlayer(url: nextURL)
        nextPlayer?.volume = 0
        nextPlayer?.play()

        let steps = 30
        let stepTime = duration / Double(steps)

        for i in 0...steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + stepTime * Double(i)) {

                let progress = Float(i) / Float(steps)

                self.currentPlayer?.volume = 1 - progress
                self.nextPlayer?.volume = progress

                if i == steps {
                    self.currentPlayer?.pause()
                    self.currentPlayer = self.nextPlayer
                    self.nextPlayer = nil
                    self.index += 1
                }
            }
        }
    }
}

extension POCPlayerManager {

    func playAmbience(localFileName: String) {

        guard let url = Bundle.main.url(forResource: localFileName,
                                        withExtension: "mp3") else { return }

        ambiencePlayer = AVPlayer(url: url)
        ambiencePlayer?.actionAtItemEnd = .none

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(loopAmbience),
            name: .AVPlayerItemDidPlayToEndTime,
            object: ambiencePlayer?.currentItem
        )

        ambiencePlayer?.volume = 0.3
        ambiencePlayer?.play()
    }

    @objc private func loopAmbience() {
        ambiencePlayer?.seek(to: .zero)
        ambiencePlayer?.play()
    }

    func stopAmbience() {
        ambiencePlayer?.pause()
    }
}

extension POCPlayerManager {

    func applySimpleEQ(gain: Float) {

        guard let item = currentPlayer?.currentItem else { return }

        let parameters = AVMutableAudioMixInputParameters()
        parameters.setVolume(gain, at: .zero)

        let mix = AVMutableAudioMix()
        mix.inputParameters = [parameters]

        item.audioMix = mix
    }
}
