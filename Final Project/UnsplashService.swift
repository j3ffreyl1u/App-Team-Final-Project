//
//  UnsplashService.swift
//  Final Project
//
//  Created by Jeffrey Liu on 11/29/25.
//

import Foundation

class UnsplashService {
    // Secret Unsplash access key here
    static let accessKey = ProcessInfo.processInfo.environment["API_KEY"]
    
    // Search Unsplash for photos based on a query
    static func searchPhotos(query: String) async throws -> [UnsplashPhoto] {
        // Make sure query is safe to use in a URL
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        
        let urlString = "https://api.unsplash.com/search/photos?query=\(encodedQuery)&per_page=10"
        let url = URL(string: urlString)!
        
        var request = URLRequest(url: url)
        request.setValue("Client-ID \(accessKey ?? "")", forHTTPHeaderField: "Authorization")
        
        // Make the network call (async)
        let (data, _) = try await URLSession.shared.data(for: request)
        
        // Decode JSON into your models
        let decoder = JSONDecoder()
        let response = try decoder.decode(UnsplashSearchResponse.self, from: data)
        
        // Return the array of photos
        return response.results
    }
}
