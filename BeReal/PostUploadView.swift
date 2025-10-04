//
//  PostUploadView.swift
//  BeReal
//
//  Created by Jesus Casasanta on 9/25/25.
//

import SwiftUI
import ParseSwift
import Photos
import UniformTypeIdentifiers
import ImageIO
import CoreLocation

public struct PostUploadView: View {
    
    @State private var selectedImage: ParseFile? = nil
    @State private var pickedUIImage: UIImage? = nil
    @State private var captionText: String = ""
    @State private var showPhotoPicker = false
    @State private var showCameraPicker = false
    @State public var photoLocation: ParseGeoPoint? = nil

    @Environment(\.dismiss) private var dismiss
    
    public var body: some View {
        VStack {
            ZStack {
                // Centered Title
                Text("BeReal")
                    .font(.largeTitle)
                    .fontWeight(.bold)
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
                        if let photoLoc = photoLocation {
                            newPost.location = photoLoc
                        } else {
                            newPost.location = nil
                        }
                        
                        newPost.save { result in
                            switch result {
                            case .success(_):
                                if var currentUser = User.current {
                                    currentUser.lastPostedDate = Date()
                                    currentUser.save{ _ in}
                                }
                                DispatchQueue.main.async {
                                    captionText = ""
                                    pickedUIImage = nil
                                    photoLocation = nil
                                    dismiss()
                                }
                            case .failure(let error):
                                print("Error saving post: \(error)")
                            }
                        }
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.black)
                    .cornerRadius(8)
                }
            }
            .padding()
            
            if let uiImage = pickedUIImage {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 200)
                    .cornerRadius(8)
                    .padding(.horizontal)
            }
            
            Button("Select image") {
                showPhotoPicker = true
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color.blue.opacity(0.1))
            .cornerRadius(8)
            .sheet(isPresented: $showPhotoPicker) {
                PhotoPicker(image: $pickedUIImage, photoLocation: $photoLocation)
            }
            
            Button("Take Photo") {
                showCameraPicker = true
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color.blue.opacity(0.1))
            .cornerRadius(8)
            .sheet(isPresented: $showCameraPicker) {
                ImagePicker(sourceType: .camera, image: $pickedUIImage, photoLocation: $photoLocation)
            }
            
            TextField("Caption", text: $captionText)
                .frame(width: 300, height: 40)
                .padding(.horizontal)
                .background(Color.gray.opacity(0.2))
                .cornerRadius(8)
                .padding(.top, 8)
            
            Spacer()
        }
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    var sourceType: UIImagePickerController.SourceType
    @Binding var image: UIImage?
    @Binding var photoLocation: ParseGeoPoint?

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        picker.allowsEditing = false
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {
        // No update needed
    }
    
    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage

                if let asset = info[.phAsset] as? PHAsset, let loc = asset.location {
                    parent.photoLocation = try? ParseGeoPoint(latitude: loc.coordinate.latitude, longitude: loc.coordinate.longitude)
                    print("Photo Coordinates: \(loc.coordinate.latitude), \(loc.coordinate.longitude)")

                    let geocoder = CLGeocoder()
                    geocoder.reverseGeocodeLocation(loc) { placemarks, error in
                        if let placemark = placemarks?.first {
                            let city = placemark.locality ?? "Unknown city"
                            let state = placemark.administrativeArea ?? "Unknown state"
                            print("Location: \(city), \(state)")
                        }
                    }
                } else {
                    // Save UIImage temporarily and extract EXIF metadata
                    if let data = uiImage.jpegData(compressionQuality: 1.0) {
                        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".jpg")
                        try? data.write(to: tempURL)

                        func coordinate(from value: Any?, ref: Any?) -> Double? {
                            guard let value = value else { return nil }
                            var coordinate: Double?

                            if let number = value as? Double {
                                coordinate = number
                            } else if let array = value as? [Double], array.count == 3 {
                                coordinate = array[0] + array[1]/60 + array[2]/3600
                            }

                            if let refStr = ref as? String {
                                if (refStr == "S" || refStr == "W"), let coord = coordinate {
                                    coordinate = -coord
                                }
                            }
                            return coordinate
                        }

                        if let imageSource = CGImageSourceCreateWithURL(tempURL as CFURL, nil),
                           let metadata = CGImageSourceCopyPropertiesAtIndex(imageSource, 0, nil) as? [CFString: Any] {

                            if let gps = metadata[kCGImagePropertyGPSDictionary] as? [CFString: Any] {
                                let lat = coordinate(from: gps[kCGImagePropertyGPSLatitude], ref: gps[kCGImagePropertyGPSLatitudeRef])
                                let lon = coordinate(from: gps[kCGImagePropertyGPSLongitude], ref: gps[kCGImagePropertyGPSLongitudeRef])

                                if let latitude = lat, let longitude = lon {
                                    parent.photoLocation = try? ParseGeoPoint(latitude: latitude, longitude: longitude)
                                    print("Final Corrected Coordinates: \(latitude), \(longitude)")

                                    let location = CLLocation(latitude: latitude, longitude: longitude)
                                    let geocoder = CLGeocoder()
                                    geocoder.reverseGeocodeLocation(location) { placemarks, error in
                                        if let placemark = placemarks?.first {
                                            let city = placemark.locality ?? "Unknown city"
                                            let state = placemark.administrativeArea ?? "Unknown state"
                                            print("Location: \(city), \(state)")
                                        }
                                    }
                                } else {
                                    parent.photoLocation = nil
                                    print("No valid GPS coordinates found")
                                }
                            }
                        }
                    }
                }
            }
            picker.dismiss(animated: true)
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}

#Preview {
    PostUploadView()
}
