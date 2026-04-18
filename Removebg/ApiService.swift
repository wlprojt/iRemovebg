//
//  ApiService.swift
//  Removebg
//
//  Created by Ricky Vishwas on 18/04/26.
//

import Foundation
import UIKit

class ApiService {

    static let shared = ApiService()

    private let baseURL = "https://removebg-production-556e.up.railway.app/remove-bg/" // 🔥 change to your API

    func removeBackground(
        image: UIImage
    ) async throws -> Data {

        guard let url = URL(string: baseURL) else {
            throw URLError(.badURL)
        }

        // 🔥 Convert UIImage → Data
        guard let imageData = image.jpegData(compressionQuality: 0.9) else {
            throw URLError(.cannotCreateFile)
        }

        // 🔥 Create request
        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        // 🔥 Body
        var body = Data()

        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n".data(using: .utf8)!)

        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body

        // 🔥 Call API
        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        return data // PNG result
    }
}
