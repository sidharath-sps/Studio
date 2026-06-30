# Studio — Project Specification

**Version:** 1.0  
**Platform:** iOS (SwiftUI) 
**Last updated:** June 2026

---

## Table of Contents

1. [Overview](#1-overview)
2. [Goals & Scope](#2-goals--scope)
3. [Functional Requirements](#3-functional-requirements)
4. [Non-Functional Requirements](#4-non-functional-requirements)
5. [Technical Stack](#5-technical-stack)
6. [Architecture](#6-architecture)
7. [Data Model & Schema](#7-data-model--schema)
8. [Feature Specifications](#8-feature-specifications)
9. [UI/UX Specification](#9-uiux-specification)
10. [Component Catalog](#10-component-catalog)
11. [Image Caching System](#11-image-caching-system)
12. [State Management](#12-state-management)
13. [Accessibility](#13-accessibility)
14. [Error Handling](#14-error-handling)
15. [Project Structure](#15-project-structure)
16. [Build & Run](#16-build--run)
17. [Design Decisions & Trade-offs](#17-design-decisions--trade-offs)
18. [Future Enhancements](#18-future-enhancements)

---

## 1. Overview

**Studio** is a native iOS product discovery application built with SwiftUI. It presents a single-screen browsing experience for approximately **4,000 home goods products** loaded from a local JSON bundle. Users can search, filter by category, sort results, and scroll through a performant product list with remotely loaded images.

The app is designed as a self-contained, offline-first catalog browser: product metadata is bundled with the app, while product images are fetched from remote URLs and cached locally for performance.

### Key Characteristics

| Attribute | Value |
|-----------|-------|
| Screens | 1 (`ProductDiscoveryView`) |
| Product count | 4,000 |
| Categories | 6 (+ "All" filter) |
| Sort options | 4 |
| Third-party dependencies | None |
| Network usage | Image loading only |
| Architecture pattern | MVVM |

---

## 2. Goals & Scope

### In Scope

- Browse a large product catalog (4,000 items) with smooth scrolling
- Full-text search across title, description, category, and brand
- Category filtering via horizontal chip selector
- Sorting by relevance, price (ascending/descending), and rating
- Remote image loading with multi-tier caching (memory + disk)
- Loading, empty, and error UI states with retry support
- Accessibility labels on interactive and informational elements
- Keyboard dismissal and scroll-to-top on filter changes

### Out of Scope (v1)

- Product detail screen / navigation to individual items
- Shopping cart, favorites, or user accounts
- Network-based product catalog API
- Push notifications or analytics
- Unit/UI test targets (architecture supports testability, tests not yet implemented)
- iPad-specific layout optimizations
- Localization / multi-language support

---

## 3. Functional Requirements

### FR-1: Product Loading

| ID | Requirement |
|----|-------------|
| FR-1.1 | On launch, the app loads all products from `items.json` in the app bundle |
| FR-1.2 | Loading state displays a centered progress indicator with "Loading products..." message |
| FR-1.3 | If loading fails, an error state is shown with the error message and a "Try Again" button |
| FR-1.4 | Product loading runs off the main thread via `Task.detached` in `ProductRepository` |

### FR-2: Product Display

| ID | Requirement |
|----|-------------|
| FR-2.1 | Products are displayed in a vertically scrollable list using `LazyVStack` |
| FR-2.2 | Each product card shows: image, category label, stock badge, title, description (2 lines max), star rating, review count, and price |
| FR-2.3 | Prices are formatted as USD currency (e.g., `$188.67`) |
| FR-2.4 | Stock status is shown as a green "In Stock" or orange "Out of Stock" badge |

### FR-3: Search

| ID | Requirement |
|----|-------------|
| FR-3.1 | A search bar allows free-text input with placeholder "Search products..." |
| FR-3.2 | Search is debounced by **300ms** to avoid excessive filtering during typing |
| FR-3.3 | Search matches (case-insensitive) against: `title`, `description`, `category.displayName`, and `brand` |
| FR-3.4 | A clear button (×) appears when search text is non-empty |
| FR-3.5 | Empty search returns all products (within active category filter) |

### FR-4: Category Filtering

| ID | Requirement |
|----|-------------|
| FR-4.1 | Horizontal scrollable chips: **All**, Home Decor, Storage, Furniture, Kitchen, Office, Pottery |
| FR-4.2 | Only one category can be active at a time; "All" clears the category filter |
| FR-4.3 | Selected chip uses blue background with white text; unselected uses gray background |
| FR-4.4 | Changing category scrolls the product list back to the top with animation |

### FR-5: Sorting

| ID | Requirement |
|----|-------------|
| FR-5.1 | Sort menu accessible from header via "Sort" button with up/down arrow icon |
| FR-5.2 | Options: Relevance, Price Low → High, Price High → Low, Highest Rated |
| FR-5.3 | Active sort option shows a checkmark in the menu |
| FR-5.4 | "Relevance" preserves the current filter/search result order (no re-sorting) |
| FR-5.5 | Default sort is **Relevance** |

### FR-6: Filter Composition

| ID | Requirement |
|----|-------------|
| FR-6.1 | Filters apply in order: **category → search → sort** |
| FR-6.2 | When no products match active filters, the empty state is displayed |
| FR-6.3 | Empty state message: "No Products Found" / "Try adjusting your search or category filter." |

### FR-7: Image Loading

| ID | Requirement |
|----|-------------|
| FR-7.1 | Product images load asynchronously from URLs in the JSON data |
| FR-7.2 | Placeholder shown while loading; fallback icon shown on failure |
| FR-7.3 | Images are cached in memory and on disk across app sessions |
| FR-7.4 | Changing an image URL (via `.id(product.imageURL)`) triggers a fresh load |

---

## 4. Non-Functional Requirements

### Performance

| ID | Requirement | Implementation |
|----|-------------|--------------|
| NFR-1 | List scrolling must remain smooth with 4,000 items | `LazyVStack` — only visible cells are laid out |
| NFR-2 | Search must not block the UI thread | Debounced in `SearchViewModel`; filtering on main actor after debounce |
| NFR-3 | JSON decoding must not block UI | `ProductRepository` uses `Task.detached` |
| NFR-4 | Image downloads must be concurrency-limited | Max 6 concurrent downloads via `ImageCache` actor |
| NFR-5 | Memory usage for images must be bounded | LRU-style memory cache capped at 500 entries |

### Reliability

| ID | Requirement |
|----|-------------|
| NFR-6 | App functions fully offline for product browsing (images may fail without network) |
| NFR-7 | Failed image loads show a graceful fallback, not a crash |
| NFR-8 | In-flight image downloads complete even if the originating view task is cancelled |

### Maintainability

| ID | Requirement |
|----|-------------|
| NFR-9 | Business logic must not live in SwiftUI views |
| NFR-10 | Search logic must be isolated and unit-testable (`SearchEngine` struct) |
| NFR-11 | Data source must be swappable via `ProductRepositoryProtocol` |
| NFR-12 | Design tokens centralized in `AppColor` and `AppConstants` |

### Compatibility

| ID | Requirement |
|----|-------------|
| NFR-13 | Minimum deployment target: **iOS 17.6** |
| NFR-14 | Built with **Xcode 16+** and **Swift 5** |
| NFR-15 | Uses `@Observable` macro (iOS 17+) for view model state |

---

## 5. Technical Stack

| Layer | Technology |
|-------|------------|
| Language | Swift 5 |
| UI Framework | SwiftUI |
| State Management | `@Observable` (Observation framework) |
| Concurrency | Swift async/await, `Task`, `actor` |
| Data Persistence | Bundle JSON (read-only), FileManager disk cache (images) |
| Networking | URLSession (images only) |
| Cryptography | CryptoKit (SHA-256 for cache file naming) |
| Dependencies | None (zero third-party packages) |

---

## 6. Architecture

### Pattern: MVVM (Model–View–ViewModel)

```
┌─────────────────────────────────────────────────────────────┐
│                        SwiftUI Views                        │
│  ProductDiscoveryView, ProductCardCell, Components...       │
└──────────────────────────┬──────────────────────────────────┘
                           │ reads state, sends actions
┌──────────────────────────▼──────────────────────────────────┐
│                       ViewModels                            │
│  ProductListViewModel ──owns──▶ SearchViewModel             │
└──────────┬───────────────────────────────┬──────────────────┘
           │                               │
┌──────────▼──────────┐         ┌──────────▼──────────┐
│     Services        │         │      Search         │
│  ProductRepository  │         │    SearchEngine     │
│    BundleLoader     │         │  (pure struct)      │
└──────────┬──────────┘         └─────────────────────┘
           │
┌──────────▼──────────┐         ┌─────────────────────┐
│       Models        │         │     Utilities       │
│ Product, Category,  │         │  ImageCache (actor) │
│ Rating, SortOption, │         │  Formatters         │
│ ViewState           │         └─────────────────────┘
└─────────────────────┘
```

### Data Flow

```mermaid
sequenceDiagram
    participant View as ProductDiscoveryView
    participant VM as ProductListViewModel
    participant SVM as SearchViewModel
    participant SE as SearchEngine
    participant Repo as ProductRepository
    participant BL as BundleLoader

    View->>VM: .task { loadProducts() }
    VM->>Repo: fetchProducts()
    Repo->>BL: loadProducts() [detached]
    BL-->>Repo: [Product]
    Repo-->>VM: [Product]
    VM->>VM: applyFiltersAndSort()
    VM-->>View: viewState = .loaded

    View->>VM: onSearchTextChanged(text)
    VM->>SVM: updateSearchText(text)
    Note over SVM: 300ms debounce
    SVM->>VM: onDebouncedSearchChange
    VM->>SE: search(products, query)
    SE-->>VM: filtered [Product]
    VM->>VM: sort(products)
    VM-->>View: displayedProducts updated
```

### Layer Responsibilities

| Layer | Responsibility | Key Types |
|-------|---------------|-----------|
| **Views** | Render UI, forward user input | `ProductDiscoveryView`, `ProductCardCell` |
| **ViewModels** | Own UI state, orchestrate filtering/sorting/loading | `ProductListViewModel`, `SearchViewModel` |
| **Search** | Pure search/filter logic | `SearchEngine` |
| **Services** | Data access abstraction | `ProductRepository`, `BundleLoader` |
| **Models** | Domain types | `Product`, `Category`, `Rating` |
| **Utilities** | Cross-cutting concerns | `ImageCache`, `PriceFormatter` |

### Dependency Injection

`ProductListViewModel` accepts optional `ProductRepositoryProtocol` and `SearchEngine` in its initializer, enabling injection for unit tests:

```swift
init(
    repository: ProductRepositoryProtocol? = nil,
    searchEngine: SearchEngine? = nil
)
```

Defaults are used in production; mocks can be passed in tests.

---

## 7. Data Model & Schema

### Product

```swift
struct Product: Identifiable, Codable, Hashable, Sendable {
    let id: String           // UUID string
    let title: String        // e.g. "Modern Chair 1"
    let description: String  // Multi-sentence product description
    let category: Category   // Enum (see below)
    let brand: String        // e.g. "West Elm"
    let price: Double        // USD, e.g. 188.67
    let rating: Rating       // Nested struct
    let imageURL: String     // Remote URL (picsum.photos)
    let inStock: Bool        // Stock availability flag
}
```

### Rating

```swift
struct Rating: Codable, Hashable, Sendable {
    let score: Double   // 0.0–5.0
    let count: Int      // Number of reviews
}
```

### Category

| Enum Case | Raw Value (JSON) |
|-----------|------------------|
| `homeDecor` | `"Home Decor"` |
| `storage` | `"Storage"` |
| `furniture` | `"Furniture"` |
| `kitchen` | `"Kitchen"` |
| `office` | `"Office"` |
| `pottery` | `"Pottery"` |

### SortOption

| Case | Display Label |
|------|---------------|
| `relevance` | Relevance |
| `priceLowToHigh` | Price Low → High |
| `priceHighToLow` | Price High → Low |
| `highestRated` | Highest Rated |

### ViewState

```swift
enum ViewState: Equatable {
    case loading
    case loaded
    case empty
    case error(String)
}
```

### JSON Schema (`items.json`)

```json
[
  {
    "id": "fdc0d309-458e-4b2b-9935-3d16fcad0d5a",
    "title": "Modern Chair 1",
    "description": "A beautifully crafted modern chair...",
    "category": "Home Decor",
    "brand": "West Elm",
    "price": 188.67,
    "rating": {
      "score": 4.8,
      "count": 1631
    },
    "imageURL": "https://picsum.photos/seed/1/400/300",
    "inStock": true
  }
]
```

- **File:** `Studio/Resources/items.json`
- **Format:** JSON array of product objects
- **Count:** 4,000 items (synthetic/generated data)
- **Size:** ~1.4 MB
- **Image source:** [picsum.photos](https://picsum.photos) with deterministic seeds (`/seed/{n}/400/300`)

---

## 8. Feature Specifications

### 8.1 Search Algorithm

**Input:** Array of `Product`, normalized query string  
**Output:** Filtered array of `Product`

**Normalization** (`String.normalized()`):
1. Trim leading/trailing whitespace
2. Lowercase
3. Collapse multiple whitespace/newlines into single spaces

**Matching** (`String.containsIgnoringCase()`):
- Both query and field values are normalized before comparison
- Substring match (not token-based or fuzzy)

**Fields searched:**
1. `product.title`
2. `product.description`
3. `product.category.displayName`
4. `product.brand`

### 8.2 Filter Pipeline

Executed in `ProductListViewModel.applyFiltersAndSort()`:

```
allProducts (4,000)
    │
    ▼ [Category filter]
filteredByCategory
    │
    ▼ [SearchEngine.search]
filteredBySearch
    │
    ▼ [Sort]
displayedProducts
```

### 8.3 Sort Behavior

| Option | Algorithm |
|--------|-----------|
| Relevance | No reordering (preserves post-filter order) |
| Price Low → High | `$0.price < $1.price` |
| Price High → Low | `$0.price > $1.price` |
| Highest Rated | `$0.rating.score > $1.rating.score` |

---

## 9. UI/UX Specification

### Screen Layout (`ProductDiscoveryView`)

```
┌─────────────────────────────────────┐
│  Discover                    [Sort] │  ← Header
│  Find your perfect home goods       │
├─────────────────────────────────────┤
│  🔍  Search products...             │  ← Search bar
├─────────────────────────────────────┤
│ [All] [Home Decor] [Storage] ... →  │  ← Category chips (horizontal scroll)
├─────────────────────────────────────┤
│ ┌─────────────────────────────────┐ │
│ │         Product Image           │ │
│ ├─────────────────────────────────┤ │
│ │ HOME DECOR          [In Stock]  │ │
│ │ Modern Chair 1                  │ │
│ │ A beautifully crafted...        │ │
│ │ ★★★★★ 4.8 (1,631)      $188.67 │ │
│ └─────────────────────────────────┘ │
│ ┌─────────────────────────────────┐ │
│ │         Product Image           │ │  ← LazyVStack (scrollable)
│ │ ...                             │ │
│ └─────────────────────────────────┘ │
└─────────────────────────────────────┘
```

### Design Tokens

#### Colors (`AppColor`)

| Token | Hex | Usage |
|-------|-----|-------|
| `background` | `#F5F5F7` | Screen background |
| `cardBackground` | `#FFFFFF` | Product card background |
| `primaryText` | `#1C1C1E` | Titles, primary content |
| `secondaryText` | `#8E8E93` | Descriptions, placeholders |
| `accentBlue` | `#007AFF` | Price, selected chips, links |
| `successGreen` | `#34C759` | In-stock badge |
| `outOfStock` | `#FF9500` | Out-of-stock badge, errors |
| `chipBackground` | `#E8E8ED` | Unselected chips, search bar |
| `starFilled` | `#FFCC00` | Filled star icons |
| `starEmpty` | `#D1D1D6` | Empty star icons |
| `shadow` | Black @ 8% | Card elevation |

#### Spacing & Layout (`AppConstants`)

| Token | Value | Usage |
|-------|-------|-------|
| `Padding.horizontal` | 16pt | Screen horizontal inset |
| `Padding.medium` | 16pt | Card internal padding |
| `Spacing.large` | 16pt | Between product cards |
| `Card.imageHeight` | 180pt | Product image height |
| `Card.radius` | 16pt | Card corner radius |
| `CornerRadius.chip` | 20pt | Category chip radius |
| `Shadow.radius` | 8pt | Card shadow blur |
| `Animation.duration` | 0.25s | Scroll-to-top animation |

### Interaction Patterns

| Interaction | Behavior |
|-------------|----------|
| Tap outside search field | Dismisses keyboard (`dismissKeyboardOnTap`) |
| Scroll while keyboard open | Dismisses keyboard interactively (`scrollDismissesKeyboard`) |
| Category change | Animated scroll to list top |
| Sort menu selection | Immediate re-sort, checkmark on active option |
| Error "Try Again" | Re-invokes `loadProducts()` |

---

## 10. Component Catalog

### Screens

| Component | File | Description |
|-----------|------|-------------|
| `ProductDiscoveryView` | `Views/Screens/` | Root screen; composes header, search, categories, and content |

### Cells

| Component | File | Description |
|-----------|------|-------------|
| `ProductCardCell` | `Views/Cells/` | Single product card with image, metadata, rating, price |

### Components

| Component | File | Description |
|-----------|------|-------------|
| `SearchBarView` | `Views/Components/` | Text field with magnifying glass and clear button |
| `CategoryChipView` | `Views/Components/` | Selectable capsule filter chip |
| `CachedAsyncImage` | `Views/Components/` | Async image loader backed by `ImageCache` |
| `RatingView` | `Views/Components/` | 5-star display with score and review count |
| `PriceView` | `Views/Components/` | Formatted USD price in accent blue |
| `StockBadgeView` | `Views/Components/` | Green/orange stock status capsule |
| `LoadingView` | `Views/Components/` | Centered spinner with message |
| `EmptyStateView` | `Views/Components/` | No-results illustration and message |
| `ErrorStateView` | `Views/Components/` | Error illustration, message, and retry button |

### View Modifiers (`View+Modifiers`)

| Modifier | Effect |
|----------|--------|
| `cardStyle()` | White background, 16pt radius, subtle shadow |
| `screenBackground()` | Light gray background ignoring safe area |
| `dismissKeyboardOnTap(isFocused:)` | Tap gesture to resign search focus |

---

## 11. Image Caching System

### Architecture

`ImageCache` is a Swift `actor` singleton (`ImageCache.shared`) providing thread-safe image data caching.

### Cache Tiers

```
Request for URL
      │
      ▼
┌─────────────┐   hit    Return Data
│ Memory Cache│──────────────▶
│ (500 max)   │
└──────┬──────┘
       │ miss
       ▼
┌─────────────┐   hit    Promote to memory → Return Data
│  Disk Cache │──────────────▶
│ (2000 max)  │
└──────┬──────┘
       │ miss
       ▼
┌─────────────┐   success   Store in memory + disk → Return Data
│  URLSession │──────────────▶
│  Download   │
└─────────────┘
```

### Configuration

| Parameter | Value |
|-----------|-------|
| Memory cache max entries | 500 |
| Disk cache max files | 2,000 |
| Max concurrent downloads | 6 |
| Disk directory | `Caches/ImageCache/` |
| File naming | SHA-256 hash of URL + `.img` extension |
| URLSession memory cache | 50 MB |
| URLSession disk cache | 200 MB |
| Request timeout | 30 seconds |

### Concurrency Features

- **In-flight deduplication:** Multiple requests for the same URL share one `Task`
- **Download slot limiting:** Semaphore-like waiter queue caps concurrent downloads at 6
- **Cancellation resilience:** `loadDataForDisplay` completes downloads even if the calling SwiftUI `.task` is cancelled (prevents blank images on fast scroll)

### `CachedAsyncImage` Lifecycle

1. On appear / URL change (`.task(id: url)`), check memory/disk cache synchronously via actor
2. If cached, display immediately
3. Otherwise show `ProgressView` placeholder
4. Download via `ImageCache.loadDataForDisplay`
5. Decode to `UIImage`/`NSImage` → SwiftUI `Image`
6. On failure, show photo icon fallback

---

## 12. State Management

### `ProductListViewModel` (@Observable, @MainActor)

| Property | Type | Access | Description |
|----------|------|--------|-------------|
| `viewState` | `ViewState` | `private(set)` | Current screen state |
| `displayedProducts` | `[Product]` | `private(set)` | Filtered + sorted products |
| `selectedCategory` | `Category?` | `private(set)` | Active category filter (`nil` = All) |
| `sortOption` | `SortOption` | `private(set)` | Active sort option |
| `searchViewModel` | `SearchViewModel` | `let` | Owned search sub-VM |
| `searchTextBinding` | `Binding<String>` | computed | Bridge to `SearchBarView` |

### `SearchViewModel` (@Observable, @MainActor)

| Property | Type | Description |
|----------|------|-------------|
| `searchText` | `String` | Live search input |
| `debouncedSearchText` | `String` | Normalized text after 300ms debounce |
| `onDebouncedSearchChange` | `((String) -> Void)?` | Callback to parent VM |

### State Transitions

```
         loadProducts()
              │
              ▼
          .loading
         ╱        ╲
   success          error
      │                │
      ▼                ▼
  .loaded/.empty    .error(msg)
                         │
                    retry() ──▶ .loading
```

`.empty` vs `.loaded` is determined by whether `displayedProducts` is empty after filtering.

---

## 13. Accessibility

| Element | Label / Trait |
|---------|---------------|
| Search field | "Search products" |
| Clear search button | "Clear search" |
| Sort menu | "Sort products" |
| Category chips | "{name} category" + `.isSelected` trait when active |
| Product card | "{title}, {category}, {price}" (children contained) |
| Rating | "Rating {score} out of 5, {count} reviews" |
| Price | "Price {formatted price}" |
| Stock badge | "In stock" / "Out of stock" |
| Empty state | Combined title + message |
| Loading view | Loading message text |
| Error retry | "Try again" |

Decorative icons (magnifying glass, stars, error triangle) are marked `accessibilityHidden(true)`.

---

## 14. Error Handling

### Bundle Loading (`BundleLoader.LoaderError`)

| Error | Cause | User Message |
|-------|-------|--------------|
| `fileNotFound` | `items.json` missing from bundle | "Could not find items.json in the app bundle." |
| `decodingFailed` | Invalid JSON or schema mismatch | "Failed to decode products: {detail}" |

### Image Loading (`ImageCacheError`)

| Error | Cause | UI Behavior |
|-------|-------|-------------|
| `invalidResponse` | Non-2xx HTTP status | Photo placeholder icon |
| `invalidImageData` | Data cannot decode to image | Photo placeholder icon |

Image errors are non-fatal and localized to individual product cards.

---

## 15. Project Structure

```
Studio/
├── StudioApp.swift                 # App entry point
│
├── Models/
│   ├── Product.swift               # Core domain model
│   ├── Category.swift              # Category enum + filter helpers
│   ├── Rating.swift                # Rating score + count
│   ├── SortOption.swift            # Sort menu options
│   └── ViewState.swift             # Screen state enum
│
├── Services/
│   ├── BundleLoader.swift          # JSON file loading + decoding
│   └── ProductRepository.swift   # Repository protocol + implementation
│
├── Search/
│   ├── SearchEngine.swift          # Pure search/filter logic
│   └── SearchViewModel.swift       # Debounced search state
│
├── ViewModels/
│   └── ProductListViewModel.swift  # Main screen orchestrator
│
├── Views/
│   ├── Screens/
│   │   └── ProductDiscoveryView.swift
│   ├── Cells/
│   │   └── ProductCardCell.swift
│   └── Components/
│       ├── CachedAsyncImage.swift
│       ├── CategoryChipView.swift
│       ├── EmptyStateView.swift
│       ├── ErrorStateView.swift
│       ├── LoadingView.swift
│       ├── PriceView.swift
│       ├── RatingView.swift
│       ├── SearchBarView.swift
│       └── StockBadgeView.swift
│
├── Resources/
│   ├── items.json                  # 4,000 product records
│   ├── Colors.swift                # AppColor design tokens
│   ├── Constants.swift             # AppConstants layout values
│   └── Assets.xcassets/            # App icon, accent color
│
├── Extensions/
│   ├── Color+Hex.swift             # Hex string → SwiftUI Color
│   ├── String+Search.swift         # Normalization + case-insensitive search
│   └── View+Modifiers.swift        # Reusable view modifiers
│
└── Utilities/
    ├── Formatters.swift            # Price, rating, count formatters
    └── ImageCache.swift            # Actor-based image cache
```

---

## 16. Build & Run

### Prerequisites

- macOS with **Xcode 16** or later
- iOS **17.6+** Simulator or device
- No CocoaPods, SPM packages, or external dependencies to install

### Steps

1. Clone or open the repository
2. Open `Studio.xcodeproj` in Xcode
3. Select an iPhone simulator (e.g., iPhone 16)
4. Build and run (`⌘R`)

### Notes

- First launch downloads product images from the network (picsum.photos)
- Subsequent launches use disk-cached images for previously viewed products
- Product data loads instantly from the local bundle

---

## 17. Design Decisions & Trade-offs

| Decision | Rationale | Trade-off |
|----------|-----------|-----------|
| **MVVM with `@Observable`** | Modern SwiftUI state without `ObservableObject` boilerplate; view models remain testable | Requires iOS 17+ |
| **Bundle JSON, no API** | Fast, offline, predictable; matches assessment scope | No real-time inventory or pricing updates |
| **Isolated `SearchEngine`** | Pure struct, easy to unit test in isolation | Slightly more files than inline filtering |
| **`LazyVStack` over `List`** | Full control over card styling and spacing | No built-in list edit/swipe actions |
| **Custom `ImageCache` actor** | Zero dependencies; tailored concurrency and persistence | More code to maintain vs. SDWebImage/Kingfisher |
| **Synthetic 4,000-item dataset** | Stress-tests scroll and filter performance | Not representative of real catalog diversity |
| **Single screen, no detail view** | Focused scope for discovery UX | Users cannot view full product details |
| **Substring search** | Simple, fast, sufficient for demo | No fuzzy matching, stemming, or ranking |
| **Category change scroll-to-top** | Prevents disorientation when filter results shrink | May annoy users who want to preserve scroll position |
| **Detached JSON loading** | Keeps main thread responsive during ~1.4 MB decode | Slight complexity vs. synchronous load for small files |

---

## 18. Future Enhancements

### High Priority

- [ ] Product detail screen with full description and larger image
- [ ] Unit tests for `SearchEngine`, `ProductListViewModel`, and `BundleLoader`
- [ ] UI tests for search, filter, and sort flows

### Medium Priority

- [ ] Replace synthetic JSON with a real API (`ProductRepository` protocol already supports swap)
- [ ] Pull-to-refresh for image re-fetch
- [ ] Favorites / wishlist with local persistence
- [ ] Search result highlighting of matched terms

### Low Priority

- [ ] iPad adaptive grid layout (2–3 columns)
- [ ] Dark mode color variants
- [ ] Localization (string catalogs)
- [ ] Skeleton loading placeholders for product cards
- [ ] Analytics for search terms and filter usage

---

## Appendix: File Inventory

| Path | Lines (approx.) | Purpose |
|------|-----------------|---------|
| `StudioApp.swift` | 10 | App entry |
| `ProductDiscoveryView.swift` | 160 | Main screen |
| `ProductListViewModel.swift` | 107 | Screen state orchestration |
| `SearchEngine.swift` | 17 | Search logic |
| `SearchViewModel.swift` | 31 | Debounced search |
| `ProductRepository.swift` | 19 | Data access |
| `BundleLoader.swift` | 45 | JSON loading |
| `ImageCache.swift` | 214 | Image caching actor |
| `CachedAsyncImage.swift` | 133 | SwiftUI image component |
| `items.json` | — | 4,000 products (~1.4 MB) |

**Total Swift source files:** 33  
**Third-party dependencies:** 0
