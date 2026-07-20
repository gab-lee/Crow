//
//  Config.swift
//  crow
//
//  Created by Gabriel Lee on 29/4/26.
//

import Foundation

struct Config {
    static let apiKey: String = {
        guard let url = Bundle.main.url(forResource: "config", withExtension: "plist"),
              let data = NSDictionary(contentsOf: url),
              let key = data["TMDB_API_KEY"] as? String else {
            fatalError("Missing API Key")
        }
        return key
    }()
}
