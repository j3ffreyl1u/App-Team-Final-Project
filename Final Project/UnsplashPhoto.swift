//
//  UnsplashPhoto.swift
//  Final Project
//
//  Created by Jeffrey Liu on 11/29/25.
//

import Foundation

// MARK: - Codable models for Unsplash API

struct UnsplashSearchResponse: Codable {
    let results: [UnsplashPhoto]
}

struct UnsplashPhoto: Identifiable, Codable {
    let id: String
    let description: String?
    let urls: UnsplashPhotoURLs
}

struct UnsplashPhotoURLs: Codable {
    let small: String
    let regular: String
}
