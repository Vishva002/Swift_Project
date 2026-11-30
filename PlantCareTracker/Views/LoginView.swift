//
//  LoginView.swift
//  PlantCareTracker
//
//  Created by Vishva on 30/11/26.

//


import SwiftUI

struct LoginView: View {

    @State private var email = ""
    @State private var password = ""

    var body: some View {

        NavigationStack {

            VStack(spacing: 25) {

                Spacer()

                // App Logo
                Image(systemName: "leaf.fill")
                    .font(.system(size: 65))
                    .foregroundStyle(.green)

                Text("Plant Care Tracker")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Welcome Back!")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text("Login to take care of your plants")
                    .foregroundStyle(.secondary)

                // Login Form
                VStack(spacing: 18) {

                    TextField("Email Address", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                    SecureField("Password", text: $password)
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                }

                // Forgot Password
                HStack {
                    Spacer()

                    Button("Forgot Password?") {
                        print("Forgot Password clicked")
                    }
                    .foregroundStyle(.green)
                }

                // Sign In Button
                Button {
                    print("Sign In clicked")
                    print("Email: \(email)")
                } label: {

                    Text("Sign In")
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.green)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                // Sign Up Navigation
                HStack {

                    Text("Don't have an account?")
                        .foregroundStyle(.secondary)

                    NavigationLink(destination: SignUpView()) {
                        Text("Sign Up")
                            .fontWeight(.bold)
                            .foregroundStyle(.green)
                    }
                }

                Spacer()
            }
            .padding(25)
            .navigationBarHidden(true)
        }
    }
}

#Preview {
    LoginView()
}

