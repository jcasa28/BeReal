//
//  PhotoPicker.swift
//  BeReal
//
//  Created by Jesus Casasanta on 9/25/25.
//

import SwiftUI
import PhotosUI
import ParseSwift
import UniformTypeIdentifiers
import ImageIO

struct PhotoPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Binding var photoLocation: ParseGeoPoint?

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .images
        config.selectionLimit = 1
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {
        // No updates needed
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: PhotoPicker
        init(_ parent: PhotoPicker) {
            self.parent = parent
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            guard let result = results.first else { return }
            let provider = result.itemProvider

            // Load UIImage for display
            if provider.canLoadObject(ofClass: UIImage.self) {
                provider.loadObject(ofClass: UIImage.self) { [weak self] image, _ in
                    DispatchQueue.main.async {
                        self?.parent.image = image as? UIImage
                    }
                }
            }

            // Extract EXIF/metadata without using PHAsset
            if provider.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
                provider.loadFileRepresentation(forTypeIdentifier: UTType.image.identifier) { [weak self] url, error in
                    guard let self = self, let url = url else { return }

                    if let data = NSData(contentsOf: url),
                       let imageSource = CGImageSourceCreateWithData(data, nil),
                       let metadata = CGImageSourceCopyPropertiesAtIndex(imageSource, 0, nil) as? [CFString: Any] {

                        // Print all metadata to console for debugging
                        print("Full metadata: \(metadata)")

                        // Extract GPS dictionary
                        if let gps = metadata[kCGImagePropertyGPSDictionary] as? [CFString: Any] {
                            // Helper function to convert value to decimal degrees (handles double or [deg, min, sec] array)
                            func coordinate(from value: Any?, ref: String?) -> Double? {
                                var coord: Double = 0.0
                                if let number = value as? Double {
                                    coord = number
                                } else if let array = value as? [Double], array.count == 3 {
                                    coord = array[0] + array[1]/60 + array[2]/3600
                                } else {
                                    return nil
                                }
                                
                                // Apply sign based on reference (N positive, S negative; E positive, W negative)
                                if let ref = ref {
                                    if ref == "S" || ref == "W" {
                                        coord = -coord
                                    }
                                }
                                return coord
                            }
                            
                            let latValue = gps[kCGImagePropertyGPSLatitude]
                            let latRef = gps[kCGImagePropertyGPSLatitudeRef] as? String
                            let lonValue = gps[kCGImagePropertyGPSLongitude]
                            let lonRef = gps[kCGImagePropertyGPSLongitudeRef] as? String
                            
                            if let latitude = coordinate(from: latValue, ref: latRef),
                               let longitude = coordinate(from: lonValue, ref: lonRef) {
                                print("Adjusted GPS Latitude: \(latitude), Longitude: \(longitude)")
                                do {
                                    let point = try ParseGeoPoint(latitude: latitude, longitude: longitude)
                                    DispatchQueue.main.async {
                                        self.parent.photoLocation = point
                                        print("ParseGeoPoint: \(point)")
                                    }
                                } catch {
                                    print("Failed to create ParseGeoPoint: \(error)")
                                    DispatchQueue.main.async {
                                        self.parent.photoLocation = nil
                                    }
                                }
                            } else {
                                print("No valid GPS data found")
                                DispatchQueue.main.async {
                                    self.parent.photoLocation = nil
                                }
                            }
                        } else {
                            print("No GPS dictionary found")
                            DispatchQueue.main.async {
                                self.parent.photoLocation = nil
                            }
                        }

                        // Optional: print Exif/TIFF for more debug
                        if let exif = metadata[kCGImagePropertyExifDictionary] as? [CFString: Any] {
                            print("EXIF Data: \(exif)")
                        }
                        if let tiff = metadata[kCGImagePropertyTIFFDictionary] as? [CFString: Any] {
                            print("TIFF Data: \(tiff)")
                        }
                    }
                }
            }
        }
    }
}
