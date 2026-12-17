
import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case missingAPIKey

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL."
        case .invalidResponse:
            return "Unable to load content."
        case .missingAPIKey:
            return "API key is missing."
        }
    }
}

final class TMDBService {

    private let baseURL = "https://api.themoviedb.org/3"

    private var apiKey: String {
        Bundle.main.object(
            forInfoDictionaryKey: "TMDB_API_KEY"
        ) as? String ?? ""
    }

    // MARK: - Trending

    func fetchTrending(
        completion: @escaping (Result<[MediaItem], Error>) -> Void
    ) {
        request(
            endpoint: "/trending/all/week",
            completion: completion
        )
    }

    // MARK: - Search

    func search(
        query: String,
        completion: @escaping (Result<[MediaItem], Error>) -> Void
    ) {
        request(
            endpoint: "/search/multi",
            parameters: [
                URLQueryItem(name: "query", value: query)
            ],
            completion: completion
        )
    }

    // MARK: - Recommendations

    func fetchByMood(
        mood: Mood,
        isTV: Bool,
        completion: @escaping (Result<[MediaItem], Error>) -> Void
    ) {
        let endpoint = isTV
            ? "/discover/tv"
            : "/discover/movie"

        let genres = isTV
            ? mood.tvGenreIDs
            : mood.movieGenreIDs

        var parameters = [
            URLQueryItem(name: "with_genres", value: genres),
            URLQueryItem(name: "sort_by", value: "popularity.desc")
        ]

        if mood == .nostalgic {
            parameters.append(
                URLQueryItem(
                    name: isTV
                        ? "first_air_date.lte"
                        : "primary_release_date.lte",
                    value: "2015-12-31"
                )
            )
        }

        request(
            endpoint: endpoint,
            parameters: parameters,
            completion: completion
        )
    }

    // MARK: - Networking

    private func request(
        endpoint: String,
        parameters: [URLQueryItem] = [],
        completion: @escaping (Result<[MediaItem], Error>) -> Void
    ) {
        guard !apiKey.isEmpty,
              !apiKey.contains("$(") else {
            completion(.failure(APIError.missingAPIKey))
            return
        }

        var components = URLComponents(
            string: baseURL + endpoint
        )

        components?.queryItems = [
            URLQueryItem(name: "api_key", value: apiKey),
            URLQueryItem(name: "language", value: "en-US")
        ] + parameters

        guard let url = components?.url else {
            completion(.failure(APIError.invalidURL))
            return
        }

        URLSession.shared.dataTask(with: url) {
            data, response, error in

            if let error {
                completion(.failure(error))
                return
            }

            guard let http = response as? HTTPURLResponse,
                  (200...299).contains(http.statusCode),
                  let data else {
                completion(.failure(APIError.invalidResponse))
                return
            }

            do {
                let decoded = try JSONDecoder().decode(
                    APIResponse.self,
                    from: data
                )

                let items = decoded.results.filter {
                    $0.mediaType != "person"
                }

                completion(.success(items))

            } catch {
                completion(.failure(error))
            }

        }.resume()
    }
}
