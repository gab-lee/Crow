//
//  ShowDetailViewModel.swift
//  crow
//
//  Created by Gabriel Lee on 14/4/26.
//

import Foundation
import Combine

class ShowDetailViewModel: ObservableObject{
    init(show: Show) {
        self.show = show
        self.status = .queued
    }
    @Published var watchlistEntry: WatchlistEntry? = nil
    @Published var status: WatchStatus
    var show: Show
    let dataService = DataService()
    
    func saveShow()-> Void{
        dataService.saveShow(show: show, status: status)
    }
    
    func fetchWatchlistEntries()-> [WatchlistEntry]{
        dataService.fetchWatchlistEntries()
    }
    
    func isShowInWatchlist(show: Show)-> Bool{
        return self.fetchWatchlistEntries().contains(where: { $0.id == Int64(show.id) })
    }
    
    func fetchWatchlistEntry() -> WatchlistEntry? {
        return dataService.fetchWatchlistEntry(for: show)
    }
    
}
