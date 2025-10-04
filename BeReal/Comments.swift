//
//  Comments.swift
//  BeReal
//
//  Created by Jesus Casasanta on 9/30/25.
//

import ParseSwift
import Foundation

struct Comment: ParseObject {
    init() {
        
    }
    
     
    var objectId: String?
    var createdAt: Date?
    var updatedAt: Date?
    var ACL: ParseACL?
    var originalData: Data?
    var text: String?
    var user: User?
    var post: Post?
    
    init(objectId: String? = nil,
         createdAt: Date? = nil,
         updatedAt: Date? = nil,
         ACL: ParseACL? = nil,
         originalData: Data? = nil,
         text: String? = nil,
         user: User? = nil,
         post: Post? = nil) {
        self.objectId = objectId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.ACL = ACL
        self.originalData = originalData
        self.text = text
        self.user = user
        self.post = post
    }
 
}
