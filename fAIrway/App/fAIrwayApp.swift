//
//  fAIrwayApp.swift
//  fAIrway
//
//  Created by Erik Verhagen
//

import SwiftUI


@main
struct fAIrwayApp: App {


    @StateObject
    private var appModel: AppModel



    init() {

        let service = PythonDataService()

        _appModel = StateObject(
            wrappedValue: AppModel(
                dataService: service
            )
        )

    }



    var body: some Scene {

        WindowGroup {

            ContentView()
                .environmentObject(appModel)

        }

    }

}
