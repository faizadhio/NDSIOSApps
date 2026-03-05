//
//  DigimonService.swift
//  NDSSimple
//

import Foundation

protocol DigimonServiceProtocol {
    func fetchDigimonList(page: Int, pageSize: Int, name: String?, attribute: String?, level: String?) async throws -> DigimonListResponse
    func fetchDigimonDetail(id: Int) async throws -> DigimonDetail
    func fetchAttributes() async throws -> [FilterItem]
    func fetchLevels() async throws -> [FilterItem]
    func fetchTypes() async throws -> [FilterItem]
    func fetchFields() async throws -> [FilterItem]
}

final class DigimonService: DigimonServiceProtocol {

    static let shared = DigimonService()
    private let baseURL = "https://digi-api.com/api/v1"
    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        session = URLSession(configuration: config)
    }

    private func request<T: Decodable>(_ urlString: String) async throws -> T {

        guard let url = URL(string: urlString) else {
            throw NetworkError.badURL
        }

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(from: url)
        } catch let urlError as URLError {
            if urlError.code == .notConnectedToInternet || urlError.code == .networkConnectionLost {
                throw NetworkError.noInternet
            }
            throw NetworkError.unknown(urlError)
        } catch {
            throw NetworkError.unknown(error)
        }

        if let httpResponse = response as? HTTPURLResponse,
           !(200...299).contains(httpResponse.statusCode) {
            throw NetworkError.serverError(httpResponse.statusCode)
        }

        do {
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingError
        }
    }

    // MARK: - Digimon List

    func fetchDigimonList(page: Int, pageSize: Int, name: String?, attribute: String?, level: String?) async throws -> DigimonListResponse {
        var components = URLComponents(string: "\(baseURL)/digimon")!
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "pageSize", value: "\(pageSize)")
        ]
        if let name = name, !name.isEmpty {
            queryItems.append(URLQueryItem(name: "name", value: name))
        }
        if let attribute = attribute, !attribute.isEmpty {
            queryItems.append(URLQueryItem(name: "attribute", value: attribute))
        }
        if let level = level, !level.isEmpty {
            queryItems.append(URLQueryItem(name: "level", value: level))
        }
        components.queryItems = queryItems

        guard let urlString = components.url?.absoluteString else { throw NetworkError.badURL }
        return try await request(urlString)
    }

    func fetchDigimonDetail(id: Int) async throws -> DigimonDetail {
        return try await request("\(baseURL)/digimon/\(id)")
    }

    func fetchAttributes() async throws -> [FilterItem] {
        let response: FilterListResponse = try await request("\(baseURL)/attribute?pageSize=100")
        return response.content.fields
    }

    func fetchLevels() async throws -> [FilterItem] {
        let response: FilterListResponse = try await request("\(baseURL)/level?pageSize=100")
        return response.content.fields
    }

    func fetchTypes() async throws -> [FilterItem] {
        let response: FilterListResponse = try await request("\(baseURL)/type?pageSize=100")
        return response.content.fields
    }

    func fetchFields() async throws -> [FilterItem] {
        let response: FilterListResponse = try await request("\(baseURL)/field?pageSize=100")
        return response.content.fields
    }
}
