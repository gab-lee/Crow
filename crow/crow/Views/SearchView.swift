//
//  SearchView.swift
//  crow
//
//  Created by Gabriel Lee on 14/4/26.
//

import SwiftUI

struct SearchView: View {
    @StateObject var viewModel = SearchViewModel()
    var body: some View {
        
        TextField(
            "search",
            text: $viewModel.query
        )
        .onChange(of: viewModel.query) {
            viewModel.searchShows()
        }
        
        List(viewModel.results) { show in
            NavigationLink(destination: ShowDetailView(viewModel: ShowDetailViewModel(show: show))) {
                HStack {
                    AsyncImage(url: URL(string: "https://image.tmdb.org/t/p/w500\(show.posterPath ?? "")")) { image in
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(width: 40, height: 60)
                    } placeholder: {
                        Color.gray
                            .frame(width: 40, height: 60)
                    }
                    Text(show.title ?? show.name ?? "Unknown")
                }
            }
        }
    }
}

#Preview {
    SearchView()
}
