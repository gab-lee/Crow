//
//  ShowDetailViewModel.swift
//  crow
//
//  Created by Gabriel Lee on 14/4/26.
//

import SwiftUI

struct ShowDetailView: View {
    @ObservedObject var viewModel: ShowDetailViewModel
    @State private var showStatusPicker = false
    var body: some View {
        
        AsyncImage(url: URL(string: "https://image.tmdb.org/t/p/w500\(viewModel.show.posterPath ?? "")")) { image in
            image
                .resizable()
                .scaledToFit()
        } placeholder: {
            Color.gray
        }
        Text(viewModel.show.title ?? viewModel.show.name ?? "Unknown").onAppear {
            var watchlistEntry = viewModel.fetchWatchlistEntry()
        }

        if let entry = viewModel.watchlistEntry {
            Text(entry.status ?? "Unknown")
        } else {
            Button("Add") {
                showStatusPicker = true
            }
        }
        HStack{
            Button("Add"){
                showStatusPicker = true
            }.sheet(isPresented: $showStatusPicker){
                VStack{
                    List(WatchStatus.allCases, id: \.self) { status in
                        Button(status.rawValue) {
                            viewModel.status = status
                            showStatusPicker = false
                        }
                    }
                }
            }
        }
        Text(viewModel.show.overview ?? "")
    }
}

#Preview {
    ShowDetailView(viewModel: ShowDetailViewModel(show: Show(id: 1, title: "Breaking Bad", name: nil, overview: "A chemistry teacher turns to crime.", posterPath: "/ztkUQFLlC19CCMYHW9o1zWhJRNq.jpg", mediaType: "tv")))
}
