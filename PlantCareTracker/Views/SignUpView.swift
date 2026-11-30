//
//  SignUpView.swift
//  PlantCareTracker
//
//  Created by Boobesh on 30/11/26.
//


import SwiftUI

struct SignUpView: View {

    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""

    var body: some View {

        VStack(spacing: 22) {

            Spacer()

            // App Logo
            Image(systemName: "leaf.fill")
                .font(.system(size: 60))
                .foregroundStyle(.green)

            Text("Create Account")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Join us and start caring for your plants")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            // Registration Form
            VStack(spacing: 15) {

                TextField("Full Name", text: $fullName)
                    .textContentType(.name)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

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

                SecureField("Confirm Password", text: $confirmPassword)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            // Sign Up Button
            Button {

                print("Sign Up clicked")
                print("Name: \(fullName)")
                print("Email: \(email)")

                if password != confirmPassword {
                    print("Passwords do not match")
                }

            } label: {

                Text("Create Account")
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.green)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            Spacer()
        }
        .padding(25)
        .navigationTitle("Sign Up")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        SignUpView()
    }
}
