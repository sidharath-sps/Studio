# Studio — Product Discovery App

A single-screen SwiftUI app for browsing, searching, filtering, and sorting ~4,000 home goods products loaded from a local JSON bundle.

> **Full specification:** See [PROJECT.md](PROJECT.md) for architecture, requirements, data models, UI tokens, and design decisions.

## What I Built

- **Product discovery screen** with search, category chips, sort menu, and a scrollable product list
- **Reusable UI components** — search bar, category chips, rating/price/stock badges, product cards, and loading/empty/error states
- **MVVM architecture** with clear separation between views, view models, services, and search logic
- **Local data loading** from `Resources/items.json` — no network calls for product data
- **Custom image caching** for remote product images via `ImageCache` + `CachedAsyncImage` (in-memory + persistent disk cache across app launches)
- Debounced search, category filtering, and sorting (relevance, price, rating)

## Architecture

```
BundleLoader → ProductRepository → ProductListViewModel → SwiftUI Views
                                        ↑
                              SearchViewModel → SearchEngine
```

**Views** only render UI. **ViewModels** own state and orchestration. **SearchEngine** is a pure struct for testable filtering. **BundleLoader** only reads and decodes JSON.

This keeps responsibilities narrow and makes each layer easy to reason about or swap (e.g. swapping the repository for a network source later).

## Key Decisions

| Decision | Why |
|----------|-----|
| **MVVM with `@Observable`** | Modern SwiftUI state management without boilerplate; view models stay testable and views stay thin |
| **Bundle JSON, no API** | Matches the assessment requirement; fast, offline-friendly, predictable |
| **Isolated `SearchEngine` + `SearchViewModel`** | Search logic is reusable, unit-testable, and debounced (300ms) away from the UI |
| **Filtering/sorting in `ProductListViewModel`** | Search and category filters compose in one place; views never contain business logic |
| **`LazyVStack` for the product list** | Only visible cells are laid out — important for ~4,000 items |
| **Custom `ImageCache` instead of SDWebImage** | No third-party dependencies; memory + disk cache keyed by URL, detached downloads, and concurrency limits keep scrolling smooth across sessions |
| **`CachedAsyncImage`** | Wraps the cache actor and survives cell reuse / scroll cancellation |
| **Centralized `AppColor` + `AppConstants`** | No magic numbers or hardcoded colors in views; easier to maintain a consistent design |
| **Small, focused files** | Components extracted early (e.g. `ProductCardCell`, `SearchBarView`) to keep views readable |
| **Scroll to top on category change** | Expected UX when switching filters — avoids showing a stale scroll position |
| **Keyboard dismiss on tap outside** | Standard iOS pattern via `@FocusState` and a reusable view modifier |

## Project Structure

```
Studio/
├── Models/          Product, Category, Rating, SortOption, ViewState
├── Services/        BundleLoader, ProductRepository
├── Search/          SearchEngine, SearchViewModel
├── ViewModels/      ProductListViewModel
├── Views/
│   ├── Screens/     ProductDiscoveryView
│   ├── Cells/       ProductCardCell
│   └── Components/  SearchBar, chips, badges, CachedAsyncImage, states
├── Resources/       items.json, Colors, Constants, Assets
├── Extensions/      Color+Hex, String+Search, View+Modifiers
└── Utilities/       ImageCache, Formatters
```

## Requirements

- Xcode 16+
- iOS 17+ (SwiftUI, `@Observable`, `NavigationStack`)
- Swift 5.10+

## Running the App

1. Open `Studio.xcodeproj` in Xcode
2. Select an iPhone or iPad simulator
3. Build and run (`⌘R`)

## Trade-offs

- **Generated `items.json`** — 4,000 synthetic products for performance testing; swap in real data by replacing the file
- **Remote images** — loaded from URLs in JSON (picsum.photos); product data itself stays local
- **Image cache** — memory cache (500 entries) plus disk cache (2,000 images) keyed by URL; survives app restarts and refreshes automatically when an image URL changes
