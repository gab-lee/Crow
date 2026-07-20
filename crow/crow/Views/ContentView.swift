//
//  ContentView.swift
//  crow
//
//  Created by Gabriel Lee on 14/4/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView{
            NavigationStack{
                HomeView()
            }.tabItem {
                Label("Home", systemImage: "house")
            }
            NavigationStack{
                SearchView()
            }.tabItem {
                Label("Search", systemImage: "magnifyingglass")
            }
            NavigationStack{
                WatchlistView()
            }
            .tabItem {
                Label("Watchlist", systemImage: "binoculars")
            }
        }
    }
}

#Preview {
    ContentView()
}


