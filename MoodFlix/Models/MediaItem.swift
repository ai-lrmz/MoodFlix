//
//  MediaItem.swift
//  MoodFlix
//
//  Created by Aida Ramazanova on 17.12.2026.
//


import Foundation

struct MediaItem: Codable {
    let id: Int
    let title: String?
    let name: String?
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let voteAverage: Double?
    let releaseDate: String?
    let firstAirDate: String?
    let mediaType: String?
    let genreIds: [Int]?

    enum CodingKeys: String, CodingKey {
        case id, title, name, overview
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case voteAverage = "vote_average"
        case releaseDate = "release_date"
        case firstAirDate = "first_air_date"
        case mediaType = "media_type"
        case genreIds = "genre_ids"
    }

    var displayTitle: String {
        title ?? name ?? "Unknown"
    }

    var year: String {
        String((releaseDate ?? firstAirDate ?? "").prefix(4))
    }

    var posterURL: URL? {
        guard let posterPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(posterPath)")
    }

    var backdropURL: URL? {
        guard let backdropPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w780\(backdropPath)")
    }

    var ratingText: String {
        String(format: "%.1f", voteAverage ?? 0)
    }
}

struct APIResponse: Codable {
    let results: [MediaItem]
}
