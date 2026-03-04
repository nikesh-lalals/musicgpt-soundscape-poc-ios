//
//  PlayerViewController.swift
//  SoundscapeTest
//
//  Created by Nikesh Shakya on 03/03/2026.
//

import UIKit

final class PlayerViewController: UIViewController {
    
    private let playButton = UIButton(type: .system)
    private let nextButton = UIButton(type: .system)
    private let prevButton = UIButton(type: .system)
    private let slider = UISlider()
    private let ambienceSwitch = UISwitch()
    private let ambienceVolumeSlider = UISlider()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .white
        setupUI()
        
        DualAudioManager.shared.load(mockTracks)
        DualAudioManager.shared.configureAmbience(localFileName: "rain")
        ambienceVolumeSlider.setValue(DualAudioManager.shared.storedAmbienceVolume, animated: false)
    }
    
    private func setupUI() {
        playButton.setTitle("Play", for: .normal)
        nextButton.setTitle("Next", for: .normal)
        prevButton.setTitle("Prev", for: .normal)
        
        let stack = UIStackView(arrangedSubviews: [
            playButton, nextButton, prevButton, slider, ambienceSwitch, ambienceVolumeSlider
        ])
        
        ambienceVolumeSlider.minimumValue = 0
        ambienceVolumeSlider.maximumValue = 1
        ambienceVolumeSlider.value = DualAudioManager.shared.storedAmbienceVolume
        ambienceVolumeSlider.isHidden = !DualAudioManager.shared.ambienceEnabled
        
        stack.axis = .vertical
        stack.spacing = 20
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stack)
        
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            slider.widthAnchor.constraint(equalTo: self.view.widthAnchor, multiplier: 0.75),
            ambienceVolumeSlider.widthAnchor.constraint(equalTo: self.view.widthAnchor, multiplier: 0.75)
        ])
        
        playButton.addTarget(self, action: #selector(playPause), for: .touchUpInside)
        nextButton.addTarget(self, action: #selector(nextTrack), for: .touchUpInside)
        prevButton.addTarget(self, action: #selector(prevTrack), for: .touchUpInside)
        slider.addTarget(self, action: #selector(seek), for: .valueChanged)
        ambienceSwitch.addTarget(self, action: #selector(toggleAmbience), for: .valueChanged)
        ambienceVolumeSlider.addTarget(self, action: #selector(updateAmbienceVolume), for: .valueChanged)
    }
    
    @objc private func playPause() {
        let manager = DualAudioManager.shared
        manager.play()
    }
    
    @objc private func nextTrack() {
        DualAudioManager.shared.playNext()
    }
    
    @objc private func prevTrack() {
        DualAudioManager.shared.playPrevious()
    }
    
    @objc private func seek() {
        DualAudioManager.shared.seek(to: Double(slider.value))
    }
    
    @objc private func toggleAmbience() {
        DualAudioManager.shared.setAmbience(ambienceSwitch.isOn)
        ambienceVolumeSlider.isHidden = !ambienceSwitch.isOn
    }
    
    @objc private func updateAmbienceVolume() {
        DualAudioManager.shared.storedAmbienceVolume = ambienceVolumeSlider.value
    }
        
}
