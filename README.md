# MoodFlix
Mood-based movie and TV recommendations, including Korean dramas. University iOS final project — Aida Ramazanova.

## Run
1. Open `MoodFlix.xcodeproj` in Xcode (the original project uses the newer `.xcproj` project format).
2. Copy your own TMDB v3 API key into `MoodFlix/Secrets.xcconfig` (replace YOUR_API_KEY). If the file is missing, create it with `TMDB_API_KEY = YOUR_API_KEY`. Config.xcconfig includes it optionally. Never commit the secret.
3. Resolve Swift packages, choose an iPhone simulator, then Run. Internet is required for live data.

## Features
Home: trending movies and Korean dramas, categories, debounced search. Mood: six choices and random recommendation. Recommendations: genre mapping and movie/series filters. Details: poster, synopsis, genres, rating, watchlist toggle. Watchlist and personal ratings persist in UserDefaults. Rating sheet returns data via RatingDelegate. Trailer uses WKWebView and TMDB videos; YouTube may restrict embedding, so an in-web-view link is offered. No full movies are streamed.

## Technologies
Swift / UIKit, Storyboard Auto Layout and stack views, collection view prototype cells, navigation and tab controllers, modal sheets, URLSession dataTask and completion closures, Codable, custom delegate, UserDefaults. Kingfisher (SPM) loads and caches posters and cancels downloads when cells are reused.

API: [TMDB documentation](https://developer.themoviedb.org/docs/getting-started). This product uses the TMDB API but is not endorsed or certified by TMDB. Add official TMDB attribution/logo in the final app as required by TMDB.

## Before submission
This version has been syntax-checked and storyboard XML references checked, but not compiled or run on macOS. Build and test on small and large iPhones, inspect Auto Layout warnings, verify trailer availability and all flows. Capture actual screenshots of Home, Mood, Recommendations, Details, Watchlist, Rating, Trailer, loading and error states; add them here. Submit the GitHub link, not the ZIP. Keep existing commit history.
