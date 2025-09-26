//
//  LoginView.swift
//  BeReal
//
//  Created by Jesus Casasanta on 9/24/25.
//

import SwiftUI
import ParseSwift

struct LoginView: View {
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var showingFeedView = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack(alignment: .center, spacing: 20) {
                
                Text("BeReal")
                    .font(.largeTitle)
                    .bold()
                    .padding()
                Spacer()
                
                Text("Login")
                    .font(.title2)
                
                TextField("Username", text: $username)
                    .frame(width: 300, height: 30)
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(10)
                
                SecureField("Password", text: $password)
                    .frame(width: 300, height: 30)
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(10)
                
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }
                
                // login button
                Button("Login") {
                    User.login(username: username, password: password) { result in
                        switch result {
                        case .success(_):
                            showingFeedView = true
                        case .failure(let error):
                            errorMessage = error.localizedDescription
                        }
                    }
                }
                .foregroundColor(.white)
                .frame(width: 300, height: 40)
                .padding()
                .background(Color.black)
                .cornerRadius(10)
                .shadow(radius: 50)
                
                // sign up button
                HStack {
                    Text("Don't have an account?")
                    NavigationLink("Sign Up") { SignUpView() }
                }
                Spacer()
                Spacer()
                Spacer()
                
            }//end Vstack
            .navigationDestination(isPresented: $showingFeedView) {
                FeedView()
            }
        }
    }
}

#Preview {
    LoginView()
}
