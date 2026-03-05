//
//  NetworkError.swift
//  NDSSimple
//

import Foundation

// MARK: - Network Error

enum NetworkError: Error, LocalizedError {
    case noInternet
    case badURL
    case serverError(Int)
    case decodingError
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .noInternet:
            return "No internet connection. Please check your network and try again."
        case .badURL:
            return "Invalid request URL. Please try again."
        case .serverError(let code):
            return "Server error (code \(code)). Please try again later."
        case .decodingError:
            return "Failed to parse data from the server."
        case .unknown(let error):
            return error.localizedDescription
        }
    }

    var systemImage: String {
        switch self {
        case .noInternet:
            return "wifi.slash"
        case .serverError:
            return "server.rack"
        default:
            return "exclamationmark.triangle.fill"
        }
    }
}
