import Foundation

final class Library {
  static let shared = Library()
  private let defaults = UserDefaults.standard
  private init() {}

  var items: [MediaItem] {
    guard let data = defaults.data(forKey: "watchlist") else {
      return []
    }
    do {
      return try JSONDecoder().decode([MediaItem].self, from: data)
    } catch {
      return []
    }
  }

  func contains(_ item: MediaItem) -> Bool {
    for saved in items {
      if saved.identity == item.identity {
        return true
      }
    }
    return false
  }

  func toggle(_ item: MediaItem) {
    var list: [MediaItem] = []
    for saved in items {
      if saved.identity != item.identity {
        list.append(saved)
      }
    }
    if !contains(item) {
      list.append(item)
    }
    if let data = try? JSONEncoder().encode(list) {
      defaults.set(data, forKey: "watchlist")
    }
  }

  func rating(_ item: MediaItem) -> Int {
    return defaults.integer(forKey: "rating-" + item.identity)
  }

  func rate(_ item: MediaItem, value: Int) {
    defaults.set(value, forKey: "rating-" + item.identity)
  }
}
