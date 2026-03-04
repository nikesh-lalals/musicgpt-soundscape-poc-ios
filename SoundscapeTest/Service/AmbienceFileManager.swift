//
//  AmbienceFileManager.swift
//  SoundscapeTest
//
//  Created by Nikesh Shakya on 03/03/2026.
//

import Foundation

final class AmbienceFileManager {
    
    static let shared = AmbienceFileManager()
    private init() {}
    
    // MARK: - Public
    
    /// Returns URL from Documents if exists, otherwise from App Bundle
    func url(for fileName: String, withExtension ext: String = "mp3") -> URL? {
        
        // 1️⃣ Check Documents directory first
        if let documentsURL = documentsURL(for: fileName, ext: ext),
           FileManager.default.fileExists(atPath: documentsURL.path) {
            return documentsURL
        }
        
        // 2️⃣ Fallback to App Bundle
        return Bundle.main.url(forResource: fileName, withExtension: ext)
    }
}

private extension AmbienceFileManager {
    
    func documentsURL(for fileName: String, ext: String) -> URL? {
        let documents = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        ).first
        
        return documents?.appendingPathComponent("\(fileName).\(ext)")
    }
}
