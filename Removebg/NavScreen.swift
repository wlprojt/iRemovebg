//
//  NavScreen.swift
//  Removebg
//
//  Created by Ricky Vishwas on 18/04/26.
//

import SwiftUI

enum Screen: Hashable {
    case result
    case background
}

struct NavScreen: View {
    @StateObject private var vm = MainViewModel()
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            BgRemoverScreen(
                vm: vm,
                onNavigateResult: {
                    path.append(Screen.result)
                }
            )
            .navigationDestination(for: Screen.self) { screen in
                switch screen {
                case .result:
                    ResultScreen(
                        vm: vm,
                        onNext: {
                            path.append(Screen.background)
                        }
                    )

                case .background:
                    AddBackgroundScreen(vm: vm)
                }
            }
        }
    }
}
