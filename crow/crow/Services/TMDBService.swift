//
//  TMDBService.swift
//  crow
//
//  Created by Gabriel Lee on 14/4/26.
//

import Foundation

class TMDBService{
    private func urlBuilder (query: String, service: String) -> URL? {
        let baseURL = "https://api.themoviedb.org/"
        let service = "3/\(service)"
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let urlString = baseURL + service + "?api_key=\(Config.apiKey)" + "&query=\(encodedQuery)"
        return URL(string: urlString)
    }
    
    func searchShows (query: String, completion: @escaping ([Show]) -> Void) {
        guard let url = urlBuilder(query: query, service: "search/multi") else { return }
        URLSession.shared.dataTask(with: url){ data, response, error in
            guard let data = data else { return }
            guard error == nil else { return }
            do{
                let decoded = try JSONDecoder().decode(TMDBResponse.self, from: data)
                completion(decoded.results)
            }
            catch{
                print("decoding error")
                completion([])
            }
            
        }.resume()
        
    }
}
