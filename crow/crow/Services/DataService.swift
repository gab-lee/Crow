//
//  DataService.swift
//  crow
//
//  Created by Gabriel Lee on 14/4/26.
//

import Foundation

class DataService{
    private let tmdbService = TMDBService()
    private let coreDataService = CoreDataService()
    
    func searchShows(query:String, completion: @escaping ([Show]) -> Void)-> Void{
        tmdbService.searchShows(query: query, completion: completion)
        
    }
    
    func saveShow(show: Show, status: WatchStatus)-> Void{
        coreDataService.saveShow(show: show, status: status)
    }
    
    func fetchWatchlistEntries() -> [WatchlistEntry]{
        coreDataService.fetchWatchlistEntries()
    }
    
    func fetchWatchlistEntry(for show: Show) -> WatchlistEntry? {
        return coreDataService.fetchWatchlistEntries().first(where: { $0.id == Int64(show.id) })
    }
    
}
