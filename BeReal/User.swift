//
//  User.swift
//  BeReal
//
//  Created by Jesus Casasanta on 9/25/25.
//

import Foundation
import ParseSwift

struct User: ParseUser {
    var emailVerified: Bool?
    var authData: [String : [String : String]?]?
    
    // ParseObject required
    var objectId: String?
    var createdAt: Date?
    var updatedAt: Date?
    var ACL: ParseACL?
    var originalData: Data?

    // User fields
    var username: String?
    var email: String?
    var password: String?


    init() {}
    
    init(username: String?, email: String?, password: String?) {
        self.username = username
        self.email = email
        self.password = password
    }
}

