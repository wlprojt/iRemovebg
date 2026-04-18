//
//  BgRemoverScreen.swift
//  Removebg
//
//  Created by Ricky Vishwas on 18/04/26.
//

import SwiftUI
import PhotosUI

struct BgRemoverScreen: View {
    @ObservedObject var vm: MainViewModel
    var onNavigateResult: () -> Void

    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                Text("Background Remover")
                    .font(.title.bold())

                // 🔥 Image Picker Button
                PhotosPicker(
                    selection: $selectedItem,
                    matching: .images
                ) {
                    ZStack {
                        Circle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 80, height: 80)

                        Image(systemName: "camera.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.blue)
                    }
                }
                .onChange(of: selectedItem) { newItem in
                    loadImage(from: newItem)
                }

                // 🔥 Selected Image Preview
                if let image = selectedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 250)
                        .clipShape(RoundedRectangle(cornerRadius: 16))

                    Button(action: {
                        vm.removeBackground(image: image)
                    }) {
                        Text("Remove Background")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(vm.loading)
                }

                // 🔥 Loading
                if vm.loading {
                    ProgressView()
                        .padding()
                }

                // 🔥 Error
                if let error = vm.error {
                    Text(error)
                        .foregroundColor(.red)
                }
            }
            .padding()
        }
        .onChange(of: vm.resultImage) { result in
            if result != nil {
                onNavigateResult()   // ✅ same as LaunchedEffect
            }
        }
    }

    // 🔥 Load image from picker
    private func loadImage(from item: PhotosPickerItem?) {
        guard let item else { return }

        Task {
            if let data = try? await item.loadTransferable(type: Data.self),
               let uiImage = UIImage(data: data) {

                selectedImage = uiImage
                vm.originalImage = uiImage
            }
        }
    }
}

