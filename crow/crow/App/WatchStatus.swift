//
//  watchStatus.swift
//  crow
//
//  Created by Gabriel Lee on 22/5/26.
//

import Foundation

enum WatchStatus: String, CaseIterable{
    case queued = "queued"
    case watching = "watching"
    case paused = "paused"
    case watched = "watched"
}
