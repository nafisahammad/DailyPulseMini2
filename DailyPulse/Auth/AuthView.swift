import SwiftUI

struct AuthView: View {
    @EnvironmentObject var auth: AuthController

    var body: some View {
        VStack(spacing: 16) {
            Text("DailyPulse")
                .font(.largeTitle).bold()

            TextField("Email", text: $auth.email)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .textFieldStyle(.roundedBorder)

            SecureField("Password (min 6 characters)", text: $auth.password)
                .textFieldStyle(.roundedBorder)

            if !auth.errorMessage.isEmpty {
                Text(auth.errorMessage)
                    .foregroundColor(.red)
                    .font(.caption)
            }

            Button(auth.isSignUp ? "Sign Up" : "Log In") {
                Task { await auth.submit() }
            }
            .buttonStyle(.borderedProminent)

            Button(auth.isSignUp ? "Already have an account? Log In" : "New here? Sign Up") {
                auth.isSignUp.toggle()
            }
            .font(.footnote)
        }
        .padding()
    }
}
