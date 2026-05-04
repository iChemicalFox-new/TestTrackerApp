import SwiftUI
import MapKit
import SwiftData

struct TrackerDetailView: View {
    let trackerId: Int

    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase

    @State private var viewModel: TrackerDetailViewModel?

    var body: some View {
        Group {
            if let viewModel {
                content(viewModel)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(viewModel?.item?.label ?? "Tracker")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            guard viewModel == nil else { return }

            let viewModel = TrackerDetailViewModel(
                trackerId: trackerId,
                modelContext: modelContext
            )

            self.viewModel = viewModel
            viewModel.load()
        }
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            await viewModel?.pollSelectedTrackerState()
        }
    }

    @ViewBuilder
    private func content(_ viewModel: TrackerDetailViewModel) -> some View {
        if let item = viewModel.item {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Label: \(item.label)")
                        .font(.headline)

                    Text("Model: \(item.model ?? "No model data")")
                    Text("Device ID: \(item.deviceId ?? "No device id data")")

                    if let latitude = item.latitude,
                       let longitude = item.longitude {
                        TrackerLocationMapView(
                            label: item.label,
                            latitude: latitude,
                            longitude: longitude,
                            heading: item.heading
                        )
                        .frame(height: 300)
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Latitude: \(latitude)")
                            Text("Longitude: \(longitude)")
                            Text("Heading: \(item.heading?.description ?? "—")")
                        }
                        .font(.subheadline)
                    } else {
                        Text("No location data")
                            .foregroundStyle(.secondary)
                    }

                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }
                }
                .padding()
            }
        } else {
            Text("No local data")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
