//
//  Mood.swift
//  MoodFlix
//
//  Created by Aida Ramazanova on 17.12.2026.
//


import Foundation

enum Mood: String, CaseIterable {
    case happy = "Happy"
    case sad = "Sad"
    case romantic = "Romantic"
    case relaxed = "Relaxed"
    case excited = "Excited"
    case nostalgic = "Nostalgic"

    var emoji: String {
        switch self {
        case .happy: return "😊"
        case .sad: return "🥺"
        case .romantic: return "💗"
        case .relaxed: return "😌"
        case .excited: return "🤩"
        case .nostalgic: return "🥹"
        }
    }

    var subtitle: String {
        switch self {
        case .happy: return "Feel-good stories"
        case .sad: return "Let it all out"
        case .romantic: return "Love is in the air"
        case .relaxed: return "Slow and cozy"
        case .excited: return "A little adventure"
        case .nostalgic: return "Back in time"
        }
    }

    var movieGenreIDs: String {
        switch self {
        case .happy: return "35"
        case .sad: return "18"
        case .romantic: return "10749"
        case .relaxed: return "10751"
        case .excited: return "28|12"
        case .nostalgic: return "18|10749"
        }
    }

    var tvGenreIDs: String {
        switch self {
        case .happy: return "35"
        case .sad: return "18"
        case .romantic: return "18|35"
        case .relaxed: return "10751"
        case .excited: return "10759"
        case .nostalgic: return "18"
        }
    }

    var colorHex: String {
        switch self {
        case .happy: return "493A25"
        case .sad: return "28364E"
        case .romantic: return "572038"
        case .relaxed: return "293F37"
        case .excited: return "45334E"
        case .nostalgic: return "48382F"
        }
    }
}
