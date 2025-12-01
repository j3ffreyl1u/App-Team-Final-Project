//
//  ContentView.swift
//  Final Project
//
//  Created by Jeffrey Liu on 11/29/25.
//

import SwiftUI

struct ContentView: View {
    //State Properties
    @State private var searchText: String = ""
    @State private var photos: [UnsplashPhoto] = []
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    
    //Helps with Counting
    @State private var currentIndex: Int = 0
    
    //Creates folders for the photos
    @State private var selectedFolder: String = "Inspo"
    private let folders = ["Inspo", "Mood Board", "Client Ideas"]
    
    //Save Photos in a dictionary named after the folder
    @State private var savedPhotos: [String: [UnsplashPhoto]] = [:]
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading){
                
                Text("PhotoBoard")
                    .font(.largeTitle)
                    .bold(true)
                    .padding()
                
                VStack(alignment: .leading, spacing: 12) {
                    
                    //Prompts User to Search for a Vibe
                    Text("Search for a Vibe")
                        .font(.headline)
                    
                    TextField("cozy room, street photography, etc", text: $searchText)
                        .textFieldStyle(.roundedBorder)
                    
                    FolderPicker(selectedFolder: $selectedFolder, allFolders: folders)
                    
                    //Search Button Format
                    Button{
                        searchButtonTapped()
                    } label: {
                        Text("Find Photos")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(searchText.isEmpty ? Color.gray.opacity(0.4) : Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    .disabled(searchText.isEmpty)
                }
                .padding()
                
                //Swipable Photo Format
                if !photos.isEmpty {
                    TabView(selection: $currentIndex) {
                        ForEach(photos.indices, id: \.self) {index in
                            PhotoCardView(photo: photos[index])
                                .padding(.horizontal)
                                .tag(index)
                        }
                    }
                    .tabViewStyle(.page)
                    .indexViewStyle(.page(backgroundDisplayMode: .always))
                    .frame(height: 350)
                    
                    //Formats the Buttons for Saving or Skipping Photos
                    HStack(spacing: 35) {
                        Button(role: .destructive) {
                            skipCurrentPhoto()
                        } label: {
                            Label("Skip", systemImage: "xmark.circle")
                                .font(.title2)
                        }
                        
                        Button {
                            saveCurrentPhoto()
                        } label: {
                            Label("Save", systemImage: "heart.circle")
                                .font(.title2)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical)
                } else {
                    Spacer()
                    Text("Search for something to start your aesthetic collection.")
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)
                    Spacer()
                }
                
                //Saves Photos Preview Using Foreach into its given Folder (reusable subview here)
                if let currentFolderPhotos = savedPhotos[selectedFolder],
                   !currentFolderPhotos.isEmpty {
                    Text("Saved in \"\(selectedFolder)\"")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(currentFolderPhotos) { photo in
                                SavedPhotoThumbnailView(photo: photo)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom)
                }
            }
            
    }
}

//Action Item Functions
    
    //Runs the Find Photos Button
    private func searchButtonTapped() {
        errorMessage = nil
        isLoading = true
        currentIndex = 0
           
        Task {
            do {
                let newPhotos = try await UnsplashService.searchPhotos(query: searchText)
                photos = newPhotos
            } catch {
               photos = []
               errorMessage = "Could not load photos: \(error.localizedDescription)"
           }
           isLoading = false
       }
    }
    
       
   //Runs the Skip Current Photo Button
   private func skipCurrentPhoto() {
       guard !photos.isEmpty else { return }
       moveToNextPhoto()
   }
   
   //Runs the Save Photo to Folder Button
   private func saveCurrentPhoto() {
       guard !photos.isEmpty else { return }
       
       let photo = photos[currentIndex]
       
       // Add to folder
       var folderArray = savedPhotos[selectedFolder] ?? []
       // You can check for duplicates if you want
       folderArray.append(photo)
       savedPhotos[selectedFolder] = folderArray
       
       moveToNextPhoto()
   }
   
   //Runs the move to next photo button
   private func moveToNextPhoto() {
       if currentIndex < photos.count - 1 {
           currentIndex += 1
       } else {
           // Reached the end
           currentIndex = 0
       }
   }
}



//Reusable Subviews
    
//Struct that represents a photo returned by the API
struct PhotoCardView: View {
    let photo: UnsplashPhoto
    
    var body: some View {
        VStack {
            if let url = URL(string: photo.urls.regular) {
                //Syncs URL of Image from API
                AsyncImage(url: url) { phase in
                    //Switches Phases of the Cases
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        Color.gray.opacity(0.3)
                    @unknown default:
                        Color.gray.opacity(0.3)
                    }
                }
                .frame(height: 260)
                .clipped()
                .cornerRadius(16)
            } else {
                Color.gray.opacity(0.3)
                    .frame(height: 260)
                    .cornerRadius(16)
            }
            Text(photo.description ?? "Untitled photo")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// Thumbnail used in ForEach (Purpose is to give a quick image to show, saves space)
struct SavedPhotoThumbnailView: View {
    let photo: UnsplashPhoto
    
    var body: some View {
        if let url = URL(string: photo.urls.small) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(width: 80, height: 80)
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    Color.gray.opacity(0.3)
                @unknown default:
                    Color.gray.opacity(0.3)
                }
            }
            .frame(width: 80, height: 80)
            .clipped()
            .cornerRadius(8)
        }
    }
}

//Picker that uses @Binding
struct FolderPicker: View {
    @Binding var selectedFolder: String
    let allFolders: [String]
    
    var body: some View {
        Picker("Save to folder", selection: $selectedFolder) {
            ForEach(allFolders, id: \.self) { folder in
                Text(folder).tag(folder)
            }
        }
        .pickerStyle(.segmented)
    }
}


#Preview {
    ContentView()
}
