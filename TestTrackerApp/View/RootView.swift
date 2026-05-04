import SwiftUI

struct RootView: View {
    @State private var viewModel: RootViewModel

    init() {
        _viewModel = State(initialValue: RootViewModel())
    }

    var body: some View {
        Group {
            switch viewModel.route {
            case .login:
                LoginView(
                    viewModel: LoginViewModel(
                        onLoginSuccess: {
                            viewModel.handleLoginSuccess()
                        }
                    )
                )

            case .trackerList:
                TrackerListView(
                    onLogout: {
                        viewModel.logout()
                    }
                )
            }
        }
        .animation(.default, value: viewModel.route)
        .overlay(alignment: .top) {
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.white)
                    .padding(8)
                    .frame(maxWidth: .infinity)
                    .background(.red)
                    .zIndex(1)
            }
        }
    }
}
