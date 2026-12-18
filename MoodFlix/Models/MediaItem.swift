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
  let originalLanguage: String?

  enum CodingKeys: String, CodingKey {
    case id, title, name, overview
    case posterPath = "poster_path"
    case backdropPath = "backdrop_path"
    case voteAverage = "vote_average"
    case releaseDate = "release_date"
    case firstAirDate = "first_air_date"
    case mediaType = "media_type"
    case genreIds = "genre_ids"
    case originalLanguage = "original_language"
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

extension MediaItem {
  var isTV: Bool { mediaType == "tv" || (mediaType == nil && name != nil) }
  var identity: String {
    if isTV { return "tv-\(id)" }
    return "movie-\(id)"
  }
  var genreText: String {
    let names = [
      28: "Action", 12: "Adventure", 16: "Animation", 35: "Comedy", 80: "Crime", 99: "Documentary",
      18: "Drama", 10751: "Family", 14: "Fantasy", 36: "History", 27: "Horror", 10402: "Music",
      9648: "Mystery", 10749: "Romance", 878: "Sci-Fi", 53: "Thriller", 10752: "War",
      10759: "Action & Adventure", 10765: "Sci-Fi & Fantasy",
    ]
    var genres: [String] = []
    for id in genreIds ?? [] {
      if let name = names[id] { genres.append(name) }
    }
    return genres.joined(separator: " · ")
  }
}
struct VideoResponse: Decodable { let results: [Trailer] }
struct Trailer: Decodable {
  let key: String
  let site: String
  let type: String
  let official: Bool?
}
