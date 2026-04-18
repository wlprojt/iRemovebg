//
//  MainViewModel.swift
//  Removebg
//
//  Created by Ricky Vishwas on 18/04/26.
//

import SwiftUI
internal import Combine

@MainActor
final class MainViewModel: ObservableObject {

    @Published var originalImage: UIImage? = nil
    @Published var resultImage: UIImage? = nil
    @Published var editedImage: UIImage? = nil
    @Published var loading: Bool = false
    @Published var error: String? = nil

    func setOriginalImage(_ image: UIImage) {
        originalImage = image
    }

    func setEditedImage(_ image: UIImage) {
        editedImage = image
    }

    func removeBackground(image: UIImage) {
        loading = true
        error = nil
        originalImage = image

        Task {
            defer { loading = false }

            do {
                let data = try await ApiService.shared.removeBackground(image: image)

                guard let outputImage = UIImage(data: data) else {
                    error = "Invalid image response"
                    return
                }

                resultImage = outputImage
                editedImage = outputImage
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    func resetEditing() {
        editedImage = resultImage
        error = nil
    }

    func clearAll() {
        originalImage = nil
        resultImage = nil
        editedImage = nil
        loading = false
        error = nil
    }
}
