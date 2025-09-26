//
//  FeedView.swift
//  BeReal
//
//  Created by Jesus Casasanta on 9/25/25.
//

import SwiftUI
import ParseSwift


struct FeedView: View {
    @State var post: Post? = nil
    
    var body: some View {
        VStack {
            ZStack {
                Text("BeReal")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    
                HStack {
                    Spacer()
                    NavigationLink("+") {
                        PostUploadView(post: $post)
                    }.padding()
                        .background(Color.black)
                        .foregroundStyle(.white)
                        .cornerRadius(5)
                        .padding()
                }//end top bar
            }//end ZStack
            
            VStack(spacing: 20) {
                Text("Recent Posts")
                VStack(spacing: 8) {
                    // Username display
                    if let username = post?.user?.username {
                        Text(username)
                            .font(.headline)
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                    }

                    // Post image display
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray.opacity(0.15))

                        if let local = post?.localImage {
                            Image(uiImage: local)
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity, maxHeight: 400)
                                .clipped()
                                .cornerRadius(12)
                        } else if let url = post?.image?.url {
                            AsyncImage(url: url) { phase in
                                switch phase {
                                case .empty:
                                    ProgressView().tint(.white)
                                        .frame(maxWidth: .infinity, maxHeight: 400)
                                case .success(let img):
                                    img.resizable()
                                        .scaledToFill()
                                        .frame(maxWidth: .infinity, maxHeight: 400)
                                        .clipped()
                                        .cornerRadius(12)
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
                    }
                    .frame(maxWidth: .infinity, maxHeight: 400)
                }
                .padding(.vertical)
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(10)
            
            Spacer()
        }
    }
}

#Preview {
    FeedView()
}
