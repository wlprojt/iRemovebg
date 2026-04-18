//
//  AddBackgroundScreen.swift
//  Removebg
//
//  Created by Ricky Vishwas on 18/04/26.
//

import SwiftUI
import PhotosUI
import UIKit

struct AddBackgroundScreen: View {
    @ObservedObject var vm: MainViewModel

    @State private var backgroundItem: PhotosPickerItem? = nil
    @State private var backgroundImage: UIImage? = nil

    @State private var scale: CGFloat = 1.0
    @State private var offset: CGSize = .zero

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Add Background")
                    .font(.title.bold())

                PhotosPicker(selection: $backgroundItem, matching: .images) {
                    Text(backgroundImage == nil ? "Choose Background Image" : "Change Background Image")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue.opacity(0.2))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .onChange(of: backgroundItem) { item in
                    loadBackground(item)
                }

                HStack {
                    button("Zoom In") {
                        scale = min(scale + 0.1, 3.0)
                    }

                    button("Zoom Out") {
                        scale = max(scale - 0.1, 0.3)
                    }

                    button("Reset") {
                        scale = 1.0
                        offset = .zero
                    }
                }

                ZStack {
                    if let bg = backgroundImage {
                        Image(uiImage: bg)
                            .resizable()
//                            .scaledToFill()
                    } else {
                        CheckerBackground()
                    }

                    if let fg = vm.editedImage {
                        Image(uiImage: fg)
                            .resizable()
                            .scaledToFit()
                            .scaleEffect(scale)
                            .offset(offset)
                            .gesture(
                                DragGesture()
                                    .onChanged { value in
                                        offset = value.translation
                                    }
                            )
                    }
                }
                .frame(height: 420)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                Button(action: saveFinalImage) {
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.system(size: 40))
                }
            }
            .padding()
        }
    }

    func button(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
    }

    func loadBackground(_ item: PhotosPickerItem?) {
        guard let item else { return }

        Task {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                backgroundImage = image
            }
        }
    }

    func saveFinalImage() {
        guard let fg = vm.editedImage else { return }

        let size = fg.size
        UIGraphicsBeginImageContextWithOptions(size, false, 0)

        if let bg = backgroundImage {
            bg.draw(in: CGRect(origin: .zero, size: size))
        }

        let baseWidth = size.width
        let baseHeight = size.height

        let scaledWidth = baseWidth * scale
        let scaledHeight = baseHeight * scale

        let x = ((size.width - scaledWidth) / 2) + offset.width
        let y = ((size.height - scaledHeight) / 2) + offset.height

        let transformedRect = CGRect(
            x: x,
            y: y,
            width: scaledWidth,
            height: scaledHeight
        )

        fg.draw(in: transformedRect)

        let finalImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        if let finalImage {
            UIImageWriteToSavedPhotosAlbum(finalImage, nil, nil, nil)
        }
    }
}
