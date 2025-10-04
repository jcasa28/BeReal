//
//  Post.swift
//  BeReal
//
//  Created by Jesus Casasanta on 9/25/25.
//
import Foundation
import ParseSwift
import UIKit

struct Post: ParseObject, Identifiable {
    // Required properties for ParseObject
    var objectId: String?
    var createdAt: Date?
    var updatedAt: Date?
    var ACL: ParseACL?
    var originalData: Data?

    var caption: String?
    var image: ParseFile?
    var user: User?   // added user reference

    // Local-only image, not saved to Parse
    var localImage: UIImage?
    
    var location: ParseGeoPoint?
    var createdAtClient: Date?
    var comments : [Comment]?
        
    

    // Empty initializer
    init() {}

    // Exclude localImage from Parse encoding/decoding
    private enum CodingKeys: String, CodingKey {
        case objectId, createdAt, updatedAt, ACL, originalData, caption, image, user, location, createdAtClient, comments
        // localImage is intentionally excluded
    }
}
extension Post {
    var displayUsername: String {
        return user?.username ?? "User"
    }
}
