import SwiftUI

// Step 1 of 4. Errors show once the user leaves a field (or taps Continue), never while typing.
// Continue saves the account in AppSession (which signs the user in) and moves to step 2
struct CreateAccount: View {
    let title: String = "Create an Account"
    let subtitle: String = "Just a few quick things to get started"
    let currentStep: Int = 1
    let totalSteps: Int = 4
    @Environment(AppSession.self) private var session

    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var passwordConf = ""

    // The fields the user has left at least once. Errors only show for these
    @State private var touched: Set<Field> = []
    // Set when Continue finds another account with this email; cleared when the email changes
    @State private var emailTaken = false
    // "Google" or "Apple" while the "not available in this demo" alert is up
    @State private var unavailableProvider: String?

    private enum Field: CaseIterable {
        case firstName, lastName, email, password, passwordConf
    }

    // Validation

    private var firstNameError: String? {
        touched.contains(.firstName) && firstName.trimmingCharacters(in: .whitespaces).isEmpty
            ? "Enter your first name." : nil
    }

    private var lastNameError: String? {
        touched.contains(.lastName) && lastName.trimmingCharacters(in: .whitespaces).isEmpty
            ? "Enter your last name." : nil
    }

    private var emailError: String? {
        if emailTaken { return "An account with this email already exists." }
        guard touched.contains(.email) else { return nil }
        if email.trimmingCharacters(in: .whitespaces).isEmpty { return "Enter your email." }
        return Validation.isValidEmail(email) ? nil : "Enter a valid email address."
    }

    private var passwordError: String? {
        touched.contains(.password) && !Validation.isValidPassword(password)
            ? "Your password doesn't meet every rule below." : nil
    }

    private var passwordConfError: String? {
        touched.contains(.passwordConf) && passwordConf != password
            ? "Passwords don't match." : nil
    }

    // Continue is enabled only when everything is valid
    private var formIsValid: Bool {
        !firstName.trimmingCharacters(in: .whitespaces).isEmpty
            && !lastName.trimmingCharacters(in: .whitespaces).isEmpty
            && Validation.isValidEmail(email)
            && Validation.isValidPassword(password)
            && passwordConf == password
            && !emailTaken
    }

    // Body

    var body: some View {
        OnboardingScaffold(
            header: ProgressHeader(
                title: title,
                subtitle: subtitle,
                currentStep: currentStep,
                totalSteps: totalSteps,
                titleSize: 28,
                centered: true
            )
        ) {
            VStack(alignment: .leading, spacing: 25) {
                socialSignUp

                LabeledField(label: "First Name*", text: $firstName, error: firstNameError) {
                    touched.insert(.firstName)
                }
                LabeledField(label: "Last Name*", text: $lastName, error: lastNameError) {
                    touched.insert(.lastName)
                }

                VStack(alignment: .leading, spacing: 8) {
                    LabeledField(label: "Email*", text: $email, kind: .email, error: emailError) {
                        touched.insert(.email)
                    }
                    if emailTaken {
                        NavigationLink(destination: Login()) {
                            Text("Log in instead →")
                                .font(.system(size: 14, weight: .bold))
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    LabeledField(label: "Password*", text: $password, kind: .password(isNew: true), error: passwordError) {
                        touched.insert(.password)
                    }
                    PasswordChecklist(password: password)
                }

                LabeledField(label: "Confirm Password*", text: $passwordConf, kind: .password(isNew: true), error: passwordConfError) {
                    touched.insert(.passwordConf)
                }
            }
        } footer: {
            Button("Continue →") {
                submit()
            }
            .buttonStyle(.primary)
            .disabled(!formIsValid)
        }
        .onChange(of: email) { emailTaken = false }
        .alert(
            "\(unavailableProvider ?? "") sign-up isn't available in this demo.",
            isPresented: Binding(
                get: { unavailableProvider != nil },
                set: { if !$0 { unavailableProvider = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Fill in the form below to create an account.")
        }
    }

    // "Sign up with" Google / Apple, then an "or" divider. Each button shows its own alert
    // (previously both shared one flag and both said "GOOGLE AUTH")
    private var socialSignUp: some View {
        VStack(spacing: 16) {
            Text("Sign up with")
                .font(.system(size: 16))
                .frame(maxWidth: .infinity)

            HStack(spacing: 18) {
                socialButton("Google")
                socialButton("Apple")
            }

            HStack(spacing: 12) {
                Rectangle().fill(Theme.border).frame(height: 1)
                Text("or").font(.system(size: 16))
                Rectangle().fill(Theme.border).frame(height: 1)
            }
        }
        .foregroundStyle(.black)
    }

    private func socialButton(_ provider: String) -> some View {
        Button {
            unavailableProvider = provider
        } label: {
            Text(provider)
                .font(.system(size: 16))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.controlHeight)
                .background(.white, in: RoundedRectangle(cornerRadius: Theme.largeRadius))
                .overlay(RoundedRectangle(cornerRadius: Theme.largeRadius).stroke(Theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    // Actions

    private func submit() {
        touched = Set(Field.allCases)
        guard formIsValid else { return }

        // On success the user is signed in and ContentView moves to the onboarding steps (no Back to this screen)
        if !session.createAccount(firstName: firstName, lastName: lastName, email: email, password: password) {
            emailTaken = true
        }
    }
}

// The live list of password rules under the Password field. Each line turns green with a
// check mark once the typed password meets it
struct PasswordChecklist: View {
    let password: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(Validation.passwordRules) { rule in
                let met = rule.isMet(password)
                Label {
                    Text(rule.description)
                } icon: {
                    Image(systemName: met ? "checkmark.circle.fill" : "circle")
                }
                .font(.system(size: 14))
                .foregroundStyle(met ? Theme.primary : Color.secondary)
                .accessibilityLabel("\(rule.description), \(met ? "met" : "not met")")
            }
        }
    }
}

#Preview {
    NavigationStack {
        CreateAccount()
    }
    .environment(AppSession())
}
