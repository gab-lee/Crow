//
//  Show.swift
//  Represents a show returned from TMDB API
//  Converts JSON into a clean Swift model
//  crow
//
//  Created by Gabriel Lee on 14/4/26.
//  Updated: 29/4/26

import Foundation

struct Show: Identifiable, Codable {
    let id: Int
    let title: String? //Movies
    let name: String? //TV shows
    let overview: String?
    let posterPath: String? //handles null case
    let mediaType: String?
    
    enum CodingKeys: String, CodingKey{
        case id, title, name, overview //necessary declaration
        case posterPath = "poster_path"
        case mediaType = "media_type"
    }
}

struct TMDBResponse: Codable {
    let results: [Show]
}
