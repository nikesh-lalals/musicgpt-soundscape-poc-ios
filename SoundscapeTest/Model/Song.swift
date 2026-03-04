//
//  Song.swift
//  SoundscapeTest
//
//  Created by Nikesh Shakya on 03/03/2026.
//

import Foundation

struct Song {
    let id: String
    let title: String
    let artistName: String
    let artistUsername: String
    let artworkURLString: String?
    let audioURLString: String
    let duration: Double
    let playCount: Int
    let likeCount: Int
    
    var artworkURL: URL? {
        guard let artworkURLString else { return nil }
        return URL(string: artworkURLString)
    }
    
    var audioURL: URL {
        URL(string: audioURLString)!
    }
}
