import Foundation

@MainActor
class AuthController: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var isSignUp = false
    @Published var errorMessage = ""
    @Published var isLoggedIn = FirebaseService.shared.isLoggedIn

    func submit() async {
        errorMessage = ""
        do {
            if isSignUp {
                try await FirebaseService.shared.signUp(email: email, password: password)
            } else {
                try await FirebaseService.shared.login(email: email, password: password)
            }
            isLoggedIn = true
            password = ""
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func logout() {
        FirebaseService.shared.logout()
        isLoggedIn = false
    }
}
