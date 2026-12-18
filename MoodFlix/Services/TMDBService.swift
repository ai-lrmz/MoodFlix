import Foundation

enum APIError: LocalizedError {
  case invalidURL, invalidResponse, missingAPIKey, noTrailer
  var errorDescription: String? {
    switch self {
    case .invalidURL: return "Invalid URL."
    case .invalidResponse: return "Unable to load content. Check your connection and API key."
    case .missingAPIKey: return "Add your TMDB key to Secrets.xcconfig."
    case .noTrailer: return "No official YouTube trailer is available."
    }
  }
}
final class TMDBService {
  // MARK: - Network request
  private func request(
    _ endpoint: String, _ params: [URLQueryItem],
    completion: @escaping (Result<Data, Error>) -> Void
  ) {
    let key = Bundle.main.object(forInfoDictionaryKey: "TMDB_API_KEY") as? String ?? ""
    guard !key.isEmpty, !key.contains("$("), key != "YOUR_API_KEY" else {
      completion(.failure(APIError.missingAPIKey))
      return
    }
    var components = URLComponents(string: "https://api.themoviedb.org/3" + endpoint)
    components?.queryItems =
      [URLQueryItem(name: "api_key", value: key), URLQueryItem(name: "language", value: "en-US")]
      + params
    guard let url = components?.url else {
      completion(.failure(APIError.invalidURL))
      return
    }
    URLSession.shared.dataTask(with: url) { data, response, error in
      if let error {
        completion(.failure(error))
        return
      }
      guard let http = response as? HTTPURLResponse,
        (200...299).contains(http.statusCode), let data
      else {
        completion(.failure(APIError.invalidResponse))
        return
      }
      completion(.success(data))
    }.resume()
  }

  private func list(
    _ path: String, _ params: [URLQueryItem] = [],
    completion: @escaping (Result<[MediaItem], Error>) -> Void
  ) {
    request(path, params) { result in
      do {
        let data = try result.get()
        let response = try JSONDecoder().decode(APIResponse.self, from: data)
        var items: [MediaItem] = []
        for item in response.results {
          if item.mediaType != "person" { items.append(item) }
        }
        completion(.success(items))
      } catch {
        completion(.failure(error))
      }
    }
  }

  // MARK: - Browse and search
  func browse(
    category: Int, query: String, completion: @escaping (Result<[MediaItem], Error>) -> Void
  ) {
    if !query.isEmpty {
      let path: String
      if category == 1 {
        path = "/search/movie"
      } else if category >= 2 {
        path = "/search/tv"
      } else {
        path = "/search/multi"
      }
      list(path, [URLQueryItem(name: "query", value: query)]) { result in
        switch result {
        case .success(let items):
          if category == 2 {
            var dramas: [MediaItem] = []
            for item in items {
              if item.originalLanguage == "ko" { dramas.append(item) }
            }
            completion(.success(dramas))
          } else {
            completion(.success(items))
          }
        case .failure(let error): completion(.failure(error))
        }
      }
      return
    }
    switch category {
    case 1: list("/trending/movie/week", completion: completion)
    case 2: korean(completion: completion)
    case 3: list("/trending/tv/week", completion: completion)
    default:
      list("/trending/all/week") { result in
        switch result {
        case .failure(let error): completion(.failure(error))
        case .success(let all):
          self.korean { koreanResult in
            switch koreanResult {
            case .failure: completion(.success(all))
            case .success(let dramas):
              var items: [MediaItem] = []
              for item in Array(all.prefix(2)) + Array(dramas.prefix(4)) + all + dramas {
                var exists = false
                for saved in items {
                  if saved.identity == item.identity { exists = true }
                }
                if !exists { items.append(item) }
              }
              completion(.success(items))
            }
          }
        }
      }
    }
  }

  private func korean(completion: @escaping (Result<[MediaItem], Error>) -> Void) {
    list(
      "/discover/tv",
      [
        URLQueryItem(name: "with_original_language", value: "ko"),
        URLQueryItem(name: "sort_by", value: "popularity.desc"),
      ], completion: completion)
  }

  // MARK: - Mood
  func recommendations(
    _ mood: Mood, tv: Bool, completion: @escaping (Result<[MediaItem], Error>) -> Void
  ) {
    var path = "/discover/movie"
    var genres = mood.movieGenreIDs
    var dateField = "primary_release_date.lte"
    if tv {
      path = "/discover/tv"
      genres = mood.tvGenreIDs
      dateField = "first_air_date.lte"
    }
    var params = [
      URLQueryItem(name: "with_genres", value: genres),
      URLQueryItem(name: "sort_by", value: "popularity.desc"),
    ]
    if mood == .nostalgic {
      params.append(URLQueryItem(name: dateField, value: "2015-12-31"))
    }
    list(path, params, completion: completion)
  }

  // MARK: - Trailer
  func trailer(_ item: MediaItem, completion: @escaping (Result<Trailer, Error>) -> Void) {
    var type = "movie"
    if item.isTV { type = "tv" }
    request("/\(type)/\(item.id)/videos", []) { result in
      do {
        let data = try result.get()
        let response = try JSONDecoder().decode(VideoResponse.self, from: data)
        var firstTrailer: Trailer?
        for video in response.results {
          if video.site == "YouTube" && video.type == "Trailer" {
            if firstTrailer == nil { firstTrailer = video }
            if video.official == true {
              firstTrailer = video
              break
            }
          }
        }
        if let video = firstTrailer {
          completion(.success(video))
        } else {
          completion(.failure(APIError.noTrailer))
        }
      } catch {
        completion(.failure(error))
      }
    }
  }
}
