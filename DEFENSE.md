# Defense guide
- MediaItem is a Codable struct; CodingKeys maps snake_case JSON. identity combines type and ID because TV and movie IDs can overlap.
- Mood is an enum; genre mapping is heuristic, not AI. Nostalgic uses a release date cutoff.
- TMDBService builds URLs with URLComponents, uses URLSession, checks HTTP status and decodes JSON with Codable. UI controllers use DispatchQueue.main.async. Search ignores outdated responses using a request number.
- GridController shares UICollectionView data source, delegate and cell sizing across Home, Recommendations and Watchlist. MovieCell resets images on reuse. All view constraints are in storyboard XML; flow-layout delegate computes item sizes.
- Navigation passes the selected MediaItem and optional Mood forward. RatingDelegate passes a score back from a modal. Library persists data with UserDefaults.
- Test: search Lovely Runner, select K-Dramas, choose Romantic, filter Series, open details, save, rate, open trailer, return to Watchlist and remove. Relaunch to verify persistence. Disable network and test Retry. Verify smallest and largest available simulator.
- Known limitations: YouTube embeds can fail due to provider restrictions; TV romance genre is approximated using drama/comedy. Watchlist uses a collection view rather than a table. No simulator screenshots are included yet.
