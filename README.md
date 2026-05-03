# NeoMyths

A social platform for gamers — discover games, share reviews, and connect with other players.

---

## Features

- **Game Discovery** — Search thousands of titles powered by the IGDB API, with cover art, release dates, aggregated ratings, screenshots, trailers, and time-to-beat data
- **Social Feed** — Follow other users and see their game reviews and posts in a home feed
- **Posts & Reviews** — Write, edit, and delete posts tied to specific games, with optional image uploads
- **Comments** — Comment on any post in a dedicated comments sheet
- **Game Library** — Save games to personal lists (e.g. Played, Want to Play, Currently Playing)
- **User Profiles** — Public profiles showing a user's posts and library
- **Authentication** — Email/password sign-up or one-tap Google Sign-In via Firebase Auth
- **Image Uploads** — Post photos stored in Firebase Storage with full-screen viewing support

---

## Tech Stack

| Layer | Technology |
|---|---|
| Language | Swift 5.9 |
| UI | SwiftUI + UIKit interop (custom `UITabBarController`) |
| Backend | Firebase (Auth, Firestore, Storage) |
| Game Data | [IGDB API](https://api-docs.igdb.com/) via Twitch |
| Auth Provider | Google Sign-In SDK |
| Minimum iOS | 17.5 |

---

## Project Structure

```
neomyths/
├── neomyths/
│   ├── neomythsApp.swift       # App entry point, Firebase + Google Sign-In setup
│   ├── ContentView.swift       # Root auth gate (signed in → RootView, else → LoginView)
│   ├── Secrets.example.swift   # Template for API credentials (copy to Secrets.swift)
│   ├── Models/                 # Codable data models (User, Post, Comment, LibraryGames…)
│   ├── ViewModels/             # ObservableObject classes, Firebase + IGDB logic
│   ├── Views/
│   │   ├── HomePage.swift
│   │   ├── GameSearch.swift
│   │   ├── GameLibraryView.swift
│   │   ├── ProfileView.swift
│   │   ├── LoginView.swift
│   │   ├── RegisterView.swift
│   │   ├── newPost.swift
│   │   └── LesserViews/        # Reusable sub-views (CardView, GamePage, CommentsSheet…)
│   └── Extensions/             # Color palette, formatting helpers, custom tab bar, IGDB helpers
└── Secrets.example.swift       # Credentials template (committed)
```

---

## Setup

### Prerequisites

- Xcode 16+
- A [Firebase](https://console.firebase.google.com/) project with **Authentication**, **Firestore**, and **Storage** enabled
- An [IGDB / Twitch Developer](https://api-docs.igdb.com/#getting-started) account for game data credentials

### 1. Clone the repo

```bash
git clone https://github.com/Berkness32/neomyths.git
cd neomyths
```

### 2. Add your Firebase config

Download `GoogleService-Info.plist` from your Firebase project console and place it inside `neomyths/neomyths/`. This file is gitignored and must be added manually.

```
neomyths/
└── neomyths/
    └── GoogleService-Info.plist   ← place here
```

### 3. Add your IGDB credentials

Copy the credentials template and fill in your own keys:

```bash
cp Secrets.example.swift neomyths/neomyths/Secrets.swift
```

Then edit `neomyths/neomyths/Secrets.swift`:

```swift
enum Secrets {
    static let igdbClientID = "your-igdb-client-id"
    static let igdbAccessToken = "your-igdb-access-token"
}
```

You can obtain these from the [Twitch Developer Console](https://dev.twitch.tv/console) after registering an app and generating a client credentials OAuth token.

### 4. Open in Xcode

Open `neomyths.xcodeproj`, select your development team under **Signing & Capabilities**, then build and run.

---

## Sensitive Files

The following files are gitignored and must **never** be committed:

| File | Contains |
|---|---|
| `neomyths/Secrets.swift` | IGDB Client ID and Access Token |
| `neomyths/GoogleService-Info.plist` | Firebase API key, project credentials |

Use `Secrets.example.swift` as a template so collaborators know what credentials are required without exposing real values.

---

## License

This project is for portfolio and educational purposes.
