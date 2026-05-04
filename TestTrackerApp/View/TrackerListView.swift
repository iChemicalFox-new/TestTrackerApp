import SwiftUI
import SwiftData

struct TrackerListView: View {
    @Environment(\.modelContext) private var modelContext

    let onLogout: () -> Void

    @State private var viewModel: TrackerListViewModel?

    var body: some View {
        NavigationStack {
            Group {
                if let viewModel {
                    VStack(spacing: 0) {
                        List(viewModel.items) { item in
                            NavigationLink(destination: TrackerDetailView(trackerId: item.id)) {
                                Text(item.label)
                            }
                        }
                        .listStyle(.plain)
                        .refreshable {
                            await viewModel.refresh()
                        }
                        .overlay(alignment: .bottom) {
                            if let errorMessage = viewModel.errorMessage {
                                ErrorBannerView(message: errorMessage)
                                    .padding(.horizontal, 16)
                                    .padding(.bottom, 12)
                                    .transition(.move(edge: .bottom).combined(with: .opacity))
                            }
                        }
                        .animation(.default, value: viewModel.errorMessage)
                    }
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle("Trackers")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Logout") {
                        onLogout()
                    }
                }
            }
        }
        .task {
            guard viewModel == nil else { return }

            let viewModel = TrackerListViewModel(modelContext: modelContext)
            self.viewModel = viewModel

            await viewModel.load()
        }
    }
}

// MARK: ErrorBannerView

struct ErrorBannerView: View {
    let message: String

    var body: some View {
        VStack(spacing: 8) {
            Text(message)
                .font(.footnote)
                .multilineTextAlignment(.center)
                .lineLimit(3)
        }
        .foregroundStyle(.red)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(
            maxWidth: .infinity,
            minHeight: 56,
            maxHeight: 100,
            alignment: .center
        )
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(radius: 4)
    }
}
