//
//  APIService.swift
//  FaceBOOK
//
//  Created by Kelly Chui on 16/10/25.
//
import UIKit

// decode the JSON response from the random URL endpoint.
struct ImageURLResponse: Decodable {
    let url: String
}

// A custom error enum. makes our error handling more specific and readable
enum APIError: Error {
    case invalidURL
    case requestFailed(Error)
    case invalidResponse
    case decodingError(Error)
    case imageDataError
}

// "data manager" or "networking layer" to communicate with the network
class APIService {
    
    // MARK: - Singleton
    
    // creates a single, globally accessible instance of APIService.
    // ensures all parts of the app use the same instance, needed for sharing the image cache.
    static let shared = APIService()
    
    // MARK: - Properties
    
    // An in-memory cache for images. NSCache is like a Dictionary but is optimized
    // for memory management and will automatically remove objects if memory is low.
    // objective: when users scroll up and down, should not re download all the same images.
    private let imageCache = NSCache<NSString, UIImage>()
    
    // Storing base URLs as constants
    private let baseURL = "https://dummyjson.com/users"
    private let randomImageAPIURL = "https://100k-faces.vercel.app/api/random-image-url"
    
    // A private initializer prevents anyone else from creating a new instance
    // of APIService, enforcing the singleton pattern.
    private init() {}
    
    // MARK: - Public Methods

    /// Fetches a paginated list of users from the dummyjson API.
    /// - Parameters:
    ///   - limit: The number of users to fetch.
    ///   - skip: The number of users to skip (for pagination).
    /// - Returns: A `UserResponse` object containing the users and pagination info.
    func fetchUsers(limit: Int, skip: Int) async throws -> UserResponse {
        // URLComponents safe way to build URLs with parameters,
        // preventing common errors with string formatting.
        guard var components = URLComponents(string: baseURL) else {
            throw APIError.invalidURL
        }
        
        components.queryItems = [
            URLQueryItem(name: "limit", value: "\(limit)"),
            URLQueryItem(name: "skip", value: "\(skip)")
        ]
        
        guard let url = components.url else {
            throw APIError.invalidURL
        }

        // `async/await` makes asynchronous network calls look like synchronous code.
        // The `try await` pauses execution here until the network call completes.
        let (data, response) = try await URLSession.shared.data(from: url)
        
        // Always check the HTTP status code. A 200-299 status means success.
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }

        // converts raw JSON data into Swift structs
        do {
            return try JSONDecoder().decode(UserResponse.self, from: data)
        } catch {
            // If decoding fails, we wrap it in our custom error for better context.
            throw APIError.decodingError(error)
        }
    }
    
    /// Fetches a user's profile image. This is a two-step process.
    /// - Parameter user: The user for whom to fetch an image.
    /// - Returns: A `UIImage` for the user.
    func fetchImage(for user: User) async throws -> UIImage {
        // Since the image URL is always random, can't use it as a cache key.
        // Instead, create a stable, unique key based on the user's ID.
        let cacheKey = "user-\(user.id)"
        
        // Check the cache first
        if let cachedImage = imageCache.object(forKey: cacheKey as NSString) {
            // If the image exists in the cache, return it immediately. This is super fast.
            return cachedImage
        }
        
        // Then fetch the random image URL from the Vercel API
        guard let apiUrl = URL(string: randomImageAPIURL) else {
            throw APIError.invalidURL
        }
        
        // here is the FIRST network call. It gets the JSON: {"url": "..."}
        let (apiData, _) = try await URLSession.shared.data(from: apiUrl)
        let imageResponse = try JSONDecoder().decode(ImageURLResponse.self, from: apiData)
        let finalImageUrlString = imageResponse.url
        
        // Next, fetch the actual image from the URL we just received
        guard let finalImageUrl = URL(string: finalImageUrlString) else {
            throw APIError.invalidURL
        }

        // here is the SECOND network call. It downloads the actual image data.
        let (imageData, response) = try await URLSession.shared.data(from: finalImageUrl)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }
        
        // Try to convert the downloaded data into a UIImage.
        guard let image = UIImage(data: imageData) else {
            throw APIError.imageDataError
        }
        
        // Save the newly downloaded image to the cache ---
        imageCache.setObject(image, forKey: cacheKey as NSString)
        
        // Finally, return the image.
        return image
    }
}
