//
//  PlayerViewControler_POC.swift
//  SoundscapeTest
//
//  Created by Nikesh Shakya on 03/03/2026.
//

import UIKit
import AVFoundation

final class PlayerViewController_POC: UIViewController {
    
    private let playButton = UIButton(type: .system)
    private let nextButton = UIButton(type: .system)
    private let prevButton = UIButton(type: .system)
    private let slider = UISlider()
    private let ambienceSwitch = UISwitch()
    
    private var isPlaying = false
    private var timeObserver: Any?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .white
        setupUI()
        setupPlayer()
        setupSliderObserver()
    }
    
    func setupPlayer() {
        
        let playlist: [URL] = [
            URL(string: "https://cdn.musicgpt.com/conversions/standard/6e510ad7-a0a1-4cba-b3a7-2e0db1b8214a/master.m3u8")!,
            URL(string: "https://lalals.s3.amazonaws.com/conversions/fc5e62ff-32b1-4cdf-806c-2e7efda5d06e.mp3")!
        ]
        
        POCPlayerManager.shared.load(urls: playlist)
    }
    
    func setupSliderObserver() {
        
        guard let player = POCPlayerManager.shared.currentPlayer else { return }
        
        timeObserver = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 1, preferredTimescale: 1),
            queue: .main
        ) { [weak self] time in
            
            guard let self,
                  let duration = player.currentItem?.duration.seconds,
                  duration.isFinite else { return }
            
            self.slider.maximumValue = Float(duration)
            self.slider.value = Float(time.seconds)
        }
        }
    
    private func setupUI() {
        playButton.setTitle("Play", for: .normal)
        nextButton.setTitle("Next", for: .normal)
        prevButton.setTitle("Prev", for: .normal)
        
        let stack = UIStackView(arrangedSubviews: [
            playButton, nextButton, prevButton, slider, ambienceSwitch
        ])
        
        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stack)
        
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
        
        playButton.addTarget(self, action: #selector(playPause), for: .touchUpInside)
        nextButton.addTarget(self, action: #selector(nextTrack), for: .touchUpInside)
        prevButton.addTarget(self, action: #selector(prevTrack), for: .touchUpInside)
        slider.addTarget(self, action: #selector(seek), for: .valueChanged)
        ambienceSwitch.addTarget(self, action: #selector(toggleAmbience), for: .valueChanged)
    }
}

private extension PlayerViewController_POC {
    
    @objc func playPause() {
        
        if isPlaying {
            POCPlayerManager.shared.pause()
            playButton.setTitle("Play", for: .normal)
        } else {
            POCPlayerManager.shared.play()
            playButton.setTitle("Pause", for: .normal)
        }
        
        isPlaying.toggle()
    }
    
    @objc func nextTrack() {
        POCPlayerManager.shared.crossfadeToNext()
    }
    
    @objc func prevTrack() {
        POCPlayerManager.shared.previous()
    }
    
    @objc func seek() {
        guard let player = POCPlayerManager.shared.currentPlayer else { return }
        let time = CMTime(seconds: Double(slider.value), preferredTimescale: 600)
        player.seek(to: time)
    }
    
    @objc func toggleAmbience() {
        if ambienceSwitch.isOn {
            POCPlayerManager.shared.playAmbience(localFileName: "rain")
        } else {
            POCPlayerManager.shared.stopAmbience()
        }
    }
}
