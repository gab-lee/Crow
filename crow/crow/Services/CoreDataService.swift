//
//  CoreDataService.swift
//  crow
//
//  Created by Gabriel Lee on 14/4/26.
//

import CoreData
import Foundation

class CoreDataService{
    private let context = PersistenceController.shared.container.viewContext
    
    func saveShow (show: Show, status: WatchStatus) -> Void {
        let entry = WatchlistEntry(context: context)
        
        entry.id = Int64(show.id)
        entry.posterPath = show.posterPath
        entry.title = show.title ?? show.name
        entry.mediaType = show.mediaType
        entry.status = status.rawValue
        entry.rating = 0.0
        
        do {
            try context.save()
        } catch {
            print("Save error: \(error)")
        }
        
    }
    
    func fetchWatchlistEntries()->[WatchlistEntry]{
        let request = WatchlistEntry.fetchRequest()

        do{
            let results = try context.fetch(request)
            return results
        } catch{
            print("Read error:\(error)")
            return []
        }
    }
    
    func deleteWatchlistEntry(watchlistEntry: WatchlistEntry) -> Void{
        context.delete(watchlistEntry)
        do {
            try context.save()
        } catch {
            print("Save error: \(error)")
        }
    }
    
    func updateWatchlistEntry(watchlistEntry: WatchlistEntry, status:String?,rating:Double?) -> Void{
        if let status = status {
            watchlistEntry.status = status
        }
        if let rating = rating {
            watchlistEntry.rating = rating
        }
        do {
            try context.save()
        } catch {
            print("Save error: \(error)")
        }
    }
}


