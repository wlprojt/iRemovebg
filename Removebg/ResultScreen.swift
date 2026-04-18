//
//  ResultScreen.swift
//  Removebg
//
//  Created by Ricky Vishwas on 18/04/26.
//

import SwiftUI
import UIKit

enum EditModeType {
    case erase
    case restore
}

struct ResultScreen: View {
    @ObservedObject var vm: MainViewModel
    var onNext: () -> Void

    @State private var editedImage: UIImage? = nil
    @State private var editMode: EditModeType = .erase
    @State private var brushSize: CGFloat = 30
    @State private var scale: CGFloat = 1.0

    @State private var undoStack: [UIImage] = []
    @State private var redoStack: [UIImage] = []
    
    @State private var showToast = false
    @State private var toastMessage = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Background Edit")
                    .font(.title.bold())

                if let image = editedImage {
                    HStack {
                        Button(action: {
                            editMode = .erase
                        }) {
                            Image(systemName: "eraser")
                                .padding(10)
                                .frame(width: 44, height: 44)
                                .background(editMode == .erase ? Color.red.opacity(0.2) : Color.clear)
                                .clipShape(Circle())
                        }

                        Button(action: {
                            editMode = .restore
                        }) {
                            Image(systemName: "arrow.counterclockwise")
                                .padding(10)
                                .frame(width: 44, height: 44)
                                .background(editMode == .restore ? Color.green.opacity(0.2) : Color.clear)
                                .clipShape(Circle())
                        }

                        button(
                            icon: "arrow.uturn.backward",
                            action: undo,
                            enabled: !undoStack.isEmpty
                        )

                        button(
                            icon: "arrow.uturn.forward",
                            action: redo,
                            enabled: !redoStack.isEmpty
                        )

                        button(icon: "plus.magnifyingglass") {
                            scale = min(scale + 0.1, 1.6)
                        }

                        button(icon: "minus.magnifyingglass") {
                            scale = max(scale - 0.1, 0.6)
                        }
                    }

                    VStack(spacing: 8) {
                        Text("Brush Size: \(Int(brushSize))")
                        Slider(value: $brushSize, in: 10...80)
                    }

                    ZStack {
                        CheckerBackground()

                        EditableImageView(
                            image: image,
                            originalImage: vm.originalImage,
                            editMode: editMode,
                            brushSize: brushSize,
                            scale: scale,
                            onStartEdit: saveUndo,
                            onChange: { updated in
                                editedImage = updated
                                vm.editedImage = updated
                            }
                        )
                    }
                    .frame(height: 350)

                    HStack(spacing: 12) {
                        Button("Add Background") {
                            if let editedImage {
                                vm.editedImage = editedImage
                            }
                            onNext()
                        }
                        .buttonStyle(.borderedProminent)

                        Button("Save") {
                            if let editedImage {
                                saveImage(editedImage)
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                } else {
                    ProgressView()
                }
            }
            .padding()
        }
        .task {
            if let edited = vm.editedImage {
                editedImage = edited
            } else if let result = vm.resultImage {
                editedImage = result
            }
        }
    }

    func button(
        icon: String,
        action: @escaping () -> Void,
        enabled: Bool = true
    ) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .padding(10)
                .frame(width: 44, height: 44)
        }
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.4)
    }
    func saveUndo() {
        if let img = editedImage {
            undoStack.append(img)
            redoStack.removeAll()
        }
    }

    func undo() {
        guard let last = undoStack.popLast(),
              let current = editedImage else { return }

        redoStack.append(current)
        editedImage = last
        vm.editedImage = last
    }

    func redo() {
        guard let last = redoStack.popLast(),
              let current = editedImage else { return }

        undoStack.append(current)
        editedImage = last
        vm.editedImage = last
    }

    func saveImage(_ image: UIImage) {
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
    }
}
