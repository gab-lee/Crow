# Crow

## Background 
Crow is a shared watch log with a timeline view.

My wife and I track shows watched on telegram, but the list is getting much too long. Instead of scanning through the long list, I thought of creating an app that helps us quickly log, track and revisit shows we experience together.

## Core Capabilities
- Search for shows (via TMDB API)
- Quickly log shows as watched or want to watch.
- Add a lightweight context (rating, notes).
- CoreData + CloudKit for storage. 

## Timeline & Roadmap 

## Architecture
MVVM + Service based structure

View → ViewModel → Service → (API / CoreData)
                  ↓
               Models
                  ↓
            Persistence

## Structure
```
Crow/
│
├── App/
│   └── CrowApp.swift
│
├── Models/
│   ├── Show.swift
│   └── Entry.swift
│
├── Views/
│   ├── HomeView.swift
│   ├── SearchView.swift
│   ├── ShowDetailView.swift
│   └── WatchlistView.swift
│
├── ViewModels/
│   ├── HomeViewModel.swift
│   ├── SearchViewModel.swift
│   └── ShowDetailViewModel.swift
│
├── Services/
│   ├── DataService.swift
│   ├── TMDBService.swift
│   └── CoreDataService.swift
│
├── Persistence/
│   └── PersistenceController.swift
│
└── Resources/
    └── Assets.xcassets
```