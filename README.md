
# MoodFlix 🎬

MoodFlix is an iOS application that recommends movies,
TV series and Korean dramas based on the user's mood.

## Developer

Aida Ramazanova

## Features

- Browse trending movies and TV series
- Search movies and Korean dramas
- Filter content by category
- Choose from six different moods
- Get mood-based recommendations
- View movie and series details
- Watch trailers inside the app
- Add and remove titles from the watchlist
- Rate movies and TV series
- Save personal ratings and favorites

## Technologies

- Swift
- UIKit
- Storyboard
- Auto Layout
- UIStackView
- UICollectionView and Custom Cells
- UINavigationController
- UITabBarController
- URLSession and Codable
- Custom Delegate Protocol
- UserDefaults
- WebKit
- Swift Package Manager

## API

The application uses The Movie Database (TMDB) API.

Documentation: https://developer.themoviedb.org/

## Swift Package

[Kingfisher](https://github.com/onevcat/Kingfisher)

Used to download and cache movie posters.

## Screenshots

| Home | Mood Selection | Recommendations |
|:---:|:---:|:---:|
| <img src="Screenshots/home.png" width="230"> | <img src="Screenshots/mood.png" width="230"> | <img src="Screenshots/recommendations.png" width="230"> |

| Details | Watchlist | App Icon |
|:---:|:---:|:---:|
| <img src="Screenshots/details.png" width="230"> | <img src="Screenshots/watchlist.png" width="230"> | <img src="Screenshots/appicon.png" width="230"> |

## How to Run

1. Clone the repository.
2. Open MoodFlix.xcodeproj in Xcode.
3. Create MoodFlix/Secrets.xcconfig.
4. Add your TMDB API key:

   TMDB_API_KEY = YOUR_API_KEY

5. Select an iPhone Simulator.
6. Build and run the application.

## Attribution

This product uses the TMDB API but is not endorsed
or certified by TMDB.

## About

iOS Development — Final Project, 2026.

