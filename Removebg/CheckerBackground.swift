//
//  CheckerBackground.swift
//  Removebg
//
//  Created by Ricky Vishwas on 18/04/26.
//

import SwiftUI

struct CheckerBackground: View {

    var cellSize: CGFloat = 18
    var lightColor: Color = .white
    var darkColor: Color = .gray.opacity(0.4)

    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in

                let cols = Int(size.width / cellSize)
                let rows = Int(size.height / cellSize)

                for x in 0...cols {
                    for y in 0...rows {

                        let isEven = (x + y) % 2 == 0
                        let color = isEven ? lightColor : darkColor

                        let rect = CGRect(
                            x: CGFloat(x) * cellSize,
                            y: CGFloat(y) * cellSize,
                            width: cellSize,
                            height: cellSize
                        )

                        context.fill(
                            Path(rect),
                            with: .color(color)
                        )
                    }
                }
            }
        }
    }
}


