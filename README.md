# NDSSimple — Digimon iOS App

A simple iOS app built with **SwiftUI + MVVM** that lets you browse, search, and filter the complete Digimon roster using the free [digi-api.com](https://digi-api.com) API.

---

## Features

- **Digimon List** — Scrollable card grid (8 cards per page) with infinite scroll
- **Search** — Real-time search by name with 0.5s debounce
- **Filter** — Filter by Attribute or Level via a bottom-sheet picker
- **Detail Screen** — Image carousel, levels, types, attributes, fields, descriptions, and skills
- **Error Handling** — Full-screen error state with retry button for network/server errors; inline retry for pagination errors
- **No retain cycles** — All async work uses Swift Concurrency (`async/await`) with proper task cancellation

---

## Requirements

| | |
|---|---|
| **Xcode** | 15+ |
| **iOS Target** | 16.0+ |
| **Swift** | 5.9+ |
| **Dependencies** | None (pure SwiftUI + URLSession) |

---

## Project Structure

```
NDSSimple/
├── Models/
│   ├── DigimonListResponse.swift   # List API response + Pageable
│   ├── DigimonDetail.swift         # Detail API response
│   └── FilterModels.swift          # Filter list response (attribute/level/type/field)
├── Network/
│   ├── DigimonService.swift        # All API calls + URLSession
│   └── NetworkError.swift          # Typed error enum
├── ViewModels/
│   ├── DigimonListViewModel.swift  # List, search, filter, infinite scroll
│   ├── DigimonDetailViewModel.swift
│   └── FilterViewModel.swift       # Loads attribute & level options in parallel
└── Views/
    ├── DigimonListView.swift        # Main screen
    ├── DigimonCardView.swift        # Card component with gradient
    ├── DigimonDetailView.swift      # Detail screen with image carousel
    ├── FilterChipView.swift         # Reusable filter chip button
    └── ErrorView.swift             # Full-screen error state
```

---

## API Endpoints Used

| Endpoint | Purpose |
|---|---|
| `GET /api/v1/digimon` | Paginated list with `name`, `attribute`, `level` filters |
| `GET /api/v1/digimon/{id}` | Full detail for a single Digimon |
| `GET /api/v1/attribute` | All attribute options for the filter chip |
| `GET /api/v1/level` | All level options for the filter chip |
| `GET /api/v1/type` | Fetched but not filterable (API limitation) |
| `GET /api/v1/field` | Fetched but not filterable (API limitation) |

> **Note:** The digi-api list endpoint only supports server-side filtering by `attribute` and `level`. Filtering by `type` or `field` is not supported by the API on the list endpoint — those values are shown only on the detail screen.

---

## Architecture

```
View  ──▶  ViewModel (@MainActor, ObservableObject)
                │
                ▼
           DigimonService (protocol + singleton)
                │
                ▼
           URLSession (async/await)
```

- **MVVM** — Views observe `@Published` properties via `@StateObject`
- **Protocol-based service** — `DigimonServiceProtocol` makes unit testing straightforward
- **Task cancellation** — Filter/search changes cancel in-flight network tasks before starting new ones
- **Debounced search** — 500ms debounce prevents excessive API calls while typing

---

## How to Run

1. Clone or download the project
2. Open `NDSSimple.xcodeproj` in Xcode
3. Select a simulator or device (iOS 16+)
4. Press `⌘R`

No additional setup or API key required.
