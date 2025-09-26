//
//  PostUploadView.swift
//  BeReal
//
//  Created by Jesus Casasanta on 9/25/25.
//

import SwiftUI
import ParseSwift

public struct PostUploadView: View {
    
    @Binding var post: Post?
    @State private var selectedImage: ParseFile? = nil
    @State private var pickedUIImage: UIImage? = nil
    @State private var captionText: String = ""
    @State private var showPhotoPicker = false
    @Environment(\.dismiss) private var dismiss
    
    public var body: some View {
        VStack {
            ZStack {
                // Centered Title
                Text("BeReal")
                    .font(.largeTitle)
                    .fontWeight(.bold)
//                    .foregroundColor(.white)
                // HStack overlays to right-align Post button
                HStack {
                    Spacer()
                    Button("Post") {
                        var newPost = Post()
                        newPost.caption = captionText
                        newPost.user = User.current  // assign current logged-in user
                        if let uiImage = pickedUIImage,
                           let imageData = uiImage.jpegData(compressionQuality: 0.8) {
                            newPost.image = ParseFile(name: "image.jpg", data: imageData)
                            newPost.localImage = uiImage   // store picked image for instant feed display
                        } else {
                            newPost.image = nil
                            newPost.localImage = nil
                        }
                        
                        newPost.save { result in
                            switch result {
                            case .success(let savedPost):
                                DispatchQueue.main.async {
                                    post = savedPost  // update binding for FeedView
                                    captionText = ""
                                    pickedUIImage = nil
                                    dismiss()
                                }
                            case .failure(let error):
                                print("Error saving post: \(error)")
                            }
                        }
                    }
                    .foregroundStyle(.white)
                    .padding()
                    .background(Color.black)
                    .cornerRadius(8)
                }
            }
            .padding(.all)
            
            if let uiImage = pickedUIImage {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 200)
                    .cornerRadius(8)
                    .padding()
            }
            
            Button("Select image") {
                showPhotoPicker = true
            }
            .sheet(isPresented: $showPhotoPicker) {
                PhotoPicker(image: $pickedUIImage)
            }
            
            TextField("Caption", text: $captionText)
                .frame(width: 300, height: 30)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(8)
            
            Spacer()
        }
    }
}
#Preview {
    PostUploadView(post: .constant(nil))
}
