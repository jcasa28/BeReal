//
//  SignUpView.swift
//  BeReal
//
//  Created by Jesus Casasanta on 9/25/25.
//
import SwiftUI

struct SignUpView: View {
    @State private var username: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var message: String = ""
    
    var body: some View {
        VStack(alignment: .center) {
            
            
            Text("BeReal")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding()
            Spacer()
                
                
            
            TextField("Username", text: $username)
                .frame(width: 300, height: 30)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)
            
            TextField("Email", text: $email)
                .frame(width: 300, height: 30)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)
            
            TextField("Password", text: $password)
                .frame(width: 300, height: 30)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)
            
            Button("Sign up"){
                
                let newUser = User(username: username, email: email, password: password)
                newUser.signup { result in
                    switch result {
                    case .success(let user):
                        message = "Signed up: \(user.username ?? "")"
                    case .failure(let error):
                        message = "Error: \(error.localizedDescription)"
                    }
                }
            }
            .frame(width: 300, height: 30)
            .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            Text(message)
                .foregroundColor(.red)
            Spacer()
        }
        Spacer()


        
        
            
    }
}

#Preview {
    SignUpView()
}
