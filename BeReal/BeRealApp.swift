//
//  BeRealApp.swift
//  BeReal
//
//  Created by Jesus Casasanta on 9/24/25.
//

import SwiftUI
import ParseSwift

@main
struct BeRealApp: App {
    init(){
        ParseSwift.initialize(
            applicationId: "lV7ACfiOo1arEwpE6nNlbO5O3WESFE382kn9FId8",
            clientKey: "tVg1sMSeZyCS3xkt0hhfVivuJEuPy0XtEtshAmIH",
            serverURL: URL(string: "https://parseapi.back4app.com")!
        )
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

