//
//  User.swift
//  FaceBOOK
//
//  Created by Kelly Chui on 16/10/25.
//

import Foundation

// matches the top-level JSON response.
struct UserResponse: Decodable {
    let users: [User]
    let total: Int
    let skip: Int
    let limit: Int
}

// MARK: - Refactored User Model

struct User: Decodable, Hashable {
    
    // --- The properties our app actually uses ---
    let id: Int
    let fullName: String // Computed from firstName + lastName
    let age: Int
    let gender: String
    let email: String
    let phone: String
    let username: String
    
    // This enum is the mapping between JSON keys and our Swift properties.
    private enum CodingKeys: String, CodingKey {
        // These match directly, so no raw value is needed.
        case id
        case age
        case gender
        case email
        case phone
        case username
        
        // We need these JSON keys to compute our `fullName` property.
        // They won't be stored directly on the struct.
        case firstName
        case lastName
    }
    
    // Custom initializer to handle the decoding logic.
    init(from decoder: Decoder) throws {
        // Get the main container for all the user data.
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // Decode all the properties that map directly.
        self.id = try container.decode(Int.self, forKey: .id)
        self.age = try container.decode(Int.self, forKey: .age)
        self.gender = try container.decode(String.self, forKey: .gender)
        self.email = try container.decode(String.self, forKey: .email)
        self.phone = try container.decode(String.self, forKey: .phone)
        self.username = try container.decode(String.self, forKey: .username)
        
        // Decode the first and last names, combine them, and assign to our `fullName` property.
        let firstName = try container.decode(String.self, forKey: .firstName)
        let lastName = try container.decode(String.self, forKey: .lastName)
        self.fullName = "\(firstName) \(lastName)"
    }
    
    // provide a custom Hashable implementation because we wrote a custom init.
    // The compiler can't synthesize it anymore. so use compare id.
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    // We also need a custom Equatable implementation.
    static func == (lhs: User, rhs: User) -> Bool {
        return lhs.id == rhs.id
    }
}


