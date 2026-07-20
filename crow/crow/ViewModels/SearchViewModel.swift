//
//  SearchViewModel.swift
//  crow
//
//  Created by Gabriel Lee on 14/4/26.
//

import Foundation
import Combine

class SearchViewModel: ObservableObject {
    @Published var query: String = ""
    @Published var results: [Show] = []
    @Published var isLoading: Bool = false
    let dataService = DataService()
    
    func searchShows()-> Void{
        isLoading = true
        dataService.searchShows(query: query){shows in
            DispatchQueue.main.async {
                self.results = shows
                self.isLoading = false
            }
        }
    }
}
