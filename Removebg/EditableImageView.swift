//
//  EditableImageView.swift
//  Removebg
//
//  Created by Ricky Vishwas on 18/04/26.
//


import SwiftUI
import UIKit

struct EditableImageView: View {
    let image: UIImage
    let originalImage: UIImage?
    let editMode: EditModeType
    let brushSize: CGFloat
    let scale: CGFloat
    let onStartEdit: () -> Void
    let onChange: (UIImage) -> Void

    @State private var currentImage: UIImage
    @State private var lastPoint: CGPoint? = nil
    @State private var brushPosition: CGPoint? = nil
    @State private var hasStartedEditing = false

    init(
        image: UIImage,
        originalImage: UIImage?,
        editMode: EditModeType,
        brushSize: CGFloat,
        scale: CGFloat,
        onStartEdit: @escaping () -> Void,
        onChange: @escaping (UIImage) -> Void
    ) {
        self.image = image
        self.originalImage = originalImage
        self.editMode = editMode
        self.brushSize = brushSize
        self.scale = scale
        self.onStartEdit = onStartEdit
        self.onChange = onChange
        _currentImage = State(initialValue: image)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Image(uiImage: currentImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .scaleEffect(scale)
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                brushPosition = value.location

                                if !hasStartedEditing {
                                    onStartEdit()
                                    hasStartedEditing = true
                                }

                                let currentPoint = value.location
                                let previousPoint = lastPoint ?? currentPoint

                                drawStroke(
                                    from: previousPoint,
                                    to: currentPoint,
                                    canvasSize: geo.size
                                )

                                lastPoint = currentPoint
                            }
                            .onEnded { _ in
                                lastPoint = nil
                                brushPosition = nil
                                hasStartedEditing = false
                                onChange(currentImage)
                            }
                    )

                if let brushPosition {
                    Circle()
                        .stroke(
                            editMode == .erase ? Color.red : Color.green,
                            lineWidth: 3
                        )
                        .frame(width: brushSize, height: brushSize)
                        .position(brushPosition)
                        .allowsHitTesting(false)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity)
        .clipped()
        .onChange(of: image) { newImage in
            currentImage = newImage
        }
    }

    private func drawStroke(from start: CGPoint, to end: CGPoint, canvasSize: CGSize) {
        let dx = end.x - start.x
        let dy = end.y - start.y
        let distance = sqrt(dx * dx + dy * dy)

        let step = max(1, brushSize * 0.35)
        let steps = max(1, Int(distance / step))

        var updatedImage = currentImage

        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let x = start.x + dx * t
            let y = start.y + dy * t

            if let newImage = applyBrush(
                to: updatedImage,
                at: CGPoint(x: x, y: y),
                canvasSize: canvasSize
            ) {
                updatedImage = newImage
            }
        }

        currentImage = updatedImage
    }

    private func applyBrush(
        to sourceImage: UIImage,
        at point: CGPoint,
        canvasSize: CGSize
    ) -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(canvasSize, false, 0)

        sourceImage.draw(in: CGRect(origin: .zero, size: canvasSize))

        guard let ctx = UIGraphicsGetCurrentContext() else {
            UIGraphicsEndImageContext()
            return nil
        }

        let rect = CGRect(
            x: point.x - brushSize / 2,
            y: point.y - brushSize / 2,
            width: brushSize,
            height: brushSize
        )

        if editMode == .erase {
            ctx.setBlendMode(.clear)
            ctx.fillEllipse(in: rect)
        } else if let originalImage {
            let clip = UIBezierPath(ovalIn: rect)
            clip.addClip()
            originalImage.draw(in: CGRect(origin: .zero, size: canvasSize))
        }

        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return newImage
    }
}
