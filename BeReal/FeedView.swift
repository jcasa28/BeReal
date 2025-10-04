//
//  FeedView.swift
//  BeReal
//
//  Created by Jesus Casasanta on 9/25/25.
//

import SwiftUI
import ParseSwift
import CoreLocation

struct FeedView: View {
    @State var posts: [Post] = []
    @State private var isLoading: Bool = false
    @State private var page = 0
    let pageSize = 10
    @State private var userLastPostDate: Date? = nil
    @Environment(\.dismiss) private var dismiss
    @State private var showPostUpload = false
    @State private var feedNeedsRefresh = false

    
    func fetchPosts(reset: Bool = false) {
        guard !isLoading else { return }
        isLoading = true
        
        if reset {
            page = 0
            posts = []
        }
        
        let query = Post.query()
            .order([.descending("createdAt")])
            .skip(page * pageSize)
            .limit(pageSize)
            .include("user")
        
        query.find { result in
            switch result {
            case .success(let newPosts):
                let now = Date()
                // Delete posts older than 24 hours from Parse
                let oldPosts = newPosts.filter { post in
                    if let createdAt = post.createdAt {
                        return createdAt < now.addingTimeInterval(-24 * 60 * 60)
                    }
                    return false
                }
                for oldPost in oldPosts {
                    oldPost.delete { _ in }
                }
                
                // Filter posts within last 24 hours
                let filteredNewPosts = newPosts.filter { post in
                    if let createdAt = post.createdAt {
                        return createdAt >= now.addingTimeInterval(-24 * 60 * 60)
                    }
                    return false
                }
                
                if reset {
                    posts = filteredNewPosts
                } else {
                    posts.append(contentsOf: filteredNewPosts)
                }
                page += 1
                
                // Remove posts older than 24 hours from existing posts
                posts.removeAll { post in
                    if let createdAt = post.createdAt {
                        return createdAt < now.addingTimeInterval(-24 * 60 * 60)
                    }
                    return false
                }
                
                // Update userLastPostDate if needed
                if let currentUser = User.current,
                   let lastPostDate = posts
                    .filter({ $0.user?.objectId == currentUser.objectId })
                    .compactMap({ $0.createdAt })
                    .max() {
                    userLastPostDate = lastPostDate
                }
            case .failure(let error):
                print("Error fetching posts: \(error)")
            }
            isLoading = false
        }
    }
    
    // Filtered posts to only show those within 24 hours of userLastPostDate
    var filteredPosts: [Post] {
        guard let userLastPostDate = userLastPostDate else {
            // If no user last post date, show all posts
            return posts
        }
        let cutoffDate = userLastPostDate.addingTimeInterval(-24 * 60 * 60)
        return posts.filter { post in
            if let createdAt = post.createdAt {
                return createdAt >= cutoffDate && createdAt <= userLastPostDate
            }
            return false
        }
    }
    
    private var headerView: some View {
        HStack{
            Button("Logout") {
                User.logout { result in
                    switch result {
                    case .success:
                        posts = []
                        page = 0
                        userLastPostDate = nil
                        dismiss()
                    case .failure(let error):
                        print("Logout error: \(error)")
                    }
                }
            }.padding(.horizontal)
                .padding(.vertical, 8)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
            Spacer()
            Text("BeReal")
                .font(.title)
                .fontWeight(.bold)
            
            
            Spacer()
            
            Button("New Post") {
                showPostUpload = true
            } .padding(.horizontal)
                .padding(.vertical, 8)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
        }
    }
    
    private var postsListView: some View {
        
    
        ScrollView {
            LazyVStack(spacing: 20) {
                Text("Recent Posts")
                ForEach(filteredPosts.indices, id: \.self) { idx in
                    PostView(post: filteredPosts[idx], userLastPostDate: userLastPostDate)
                        .padding(.vertical)
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(10)
                        .onAppear {
                            if idx == filteredPosts.count - 1 {
                                fetchPosts()
                            }
                        }
                }
                if isLoading {
                    ProgressView()
                        .padding()
                }
            }
            .padding(.top)
            .refreshable {
                fetchPosts(reset: true)
            }
            .onAppear {
                if posts.isEmpty {
                    fetchPosts()
                }
            }
        }
    }
    

          
          
    
    
    var body: some View {
        NavigationView {
            VStack {
                headerView
                postsListView
            }
          
            .sheet(isPresented: $showPostUpload, onDismiss: {
                feedNeedsRefresh = true
            }) {
                PostUploadView()
            }
            .onChange(of: feedNeedsRefresh) { newValue in
                if newValue {
                    fetchPosts(reset: true)
                    feedNeedsRefresh = false
                }
            }
            .navigationBarBackButtonHidden(true)
        }
        .navigationBarBackButtonHidden(true)
    }
}

struct PostView: View {
    let post: Post
    let userLastPostDate: Date?
    @State private var locationName: String = ""
    @State private var comment: String = ""
    @State private var comments: [String] = []
    
    private func shouldBlur() -> Bool {
        guard let userLastPostDate = userLastPostDate else {
            // If you haven't posted, blur all other users
            return post.user?.objectId != User.current?.objectId
        }
        guard let createdAt = post.createdAt else { return false }
        let cutoffDate = userLastPostDate.addingTimeInterval(-24 * 60 * 60)
        return !(createdAt >= cutoffDate && createdAt <= userLastPostDate)
    }
    
    private func reverseGeocode() {
        guard let location = post.location else {
            locationName = ""
            return
        }
        let clLocation = CLLocation(latitude: location.latitude, longitude: location.longitude)
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(clLocation) { placemarks, error in
            if let placemark = placemarks?.first {
                if let name = placemark.name {
                    locationName = name
                } else if let locality = placemark.locality {
                    locationName = locality
                } else if let administrativeArea = placemark.administrativeArea {
                    locationName = administrativeArea
                } else {
                    locationName = String(format: "%.4f, %.4f", location.latitude, location.longitude)
                }
            } else {
                locationName = String(format: "%.4f, %.4f", location.latitude, location.longitude)
            }
        }
    }
    
    @ViewBuilder
    private func asyncImageView(url: URL) -> some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .empty:
                ProgressView()
                    .tint(.white)
                    .frame(maxWidth: .infinity, maxHeight: 400)
            case .success(let img):
                img.resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: 400)
                    .clipped()
                    .cornerRadius(12)
                    .blur(radius: shouldBlur() ? 5 : 0)
            case .failure:
                Image(systemName: "photo")
                    .font(.largeTitle)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, maxHeight: 400)
            @unknown default:
                EmptyView()
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 8) {
            HStack{
            // Username display at top of post
//                if let postUser = post.user {
                Text(post.user?.username ?? "User")
                        .font(.headline)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                    Spacer()
                    
                    if !locationName.isEmpty {
                        Text("📍 \(locationName)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    
//                }
                
                
            }
            

            // Post image display with optional blur
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.15))

                if let local = post.localImage {
                    Image(uiImage: local)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: 400)
                        .clipped()
                        .cornerRadius(12)
                        .blur(radius: shouldBlur() ? 5 : 0)
                } else {
                    if let url = post.image?.url {
                        asyncImageView(url: url)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: 400)
            
            // Location and time display
            VStack(spacing: 4) {
                
                
                HStack {
                    Spacer()
                    if let createdAt = post.createdAt {
                        Text("\(Int(Date().timeIntervalSince(createdAt) / 3600))h ago")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(comments, id: \.self) { c in
                        HStack{
                            Text(post.displayUsername)
                                .font(.subheadline)
                                .fontWeight(.bold)
                            Text(c)
                                .font(.subheadline)
                                .padding(.horizontal)
                        }
                    }
                    HStack {
                        TextField("Add a comment...", text: $comment)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        Button("Post") {
                            if !comment.isEmpty {
                            
                                comments.append(comment)
                                comment = ""
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                }
            }
            
        }
        .onAppear {
            reverseGeocode()
        }
    }
}

#Preview {
    FeedView()
}
