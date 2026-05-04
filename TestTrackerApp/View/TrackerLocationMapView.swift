import SwiftUI
import MapKit

struct TrackerLocationMapView: View {
    let label: String
    let latitude: Double
    let longitude: Double
    let heading: Int?

    @State private var cameraPosition: MapCameraPosition
    @State private var latitudeDelta: Double = Constants.initialDelta
    @State private var longitudeDelta: Double = Constants.initialDelta

    private var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(
            latitude: latitude,
            longitude: longitude
        )
    }

    init(label: String, latitude: Double, longitude: Double, heading: Int?) {
        self.label = label
        self.latitude = latitude
        self.longitude = longitude
        self.heading = heading

        let coordinate = CLLocationCoordinate2D(
            latitude: latitude,
            longitude: longitude
        )

        _cameraPosition = State(
            initialValue: .region(
                MKCoordinateRegion(
                    center: coordinate,
                    span: MKCoordinateSpan(
                        latitudeDelta: Constants.initialDelta,
                        longitudeDelta: Constants.initialDelta
                    )
                )
            )
        )
    }

    var body: some View {
        Map(position: $cameraPosition) {
            Annotation("", coordinate: coordinate) {
                VStack(spacing: 4) {
                    Image(systemName: "location.north.fill")
                        .font(.title2)
                        .rotationEffect(.degrees(Double(heading ?? 0)))

                    Text(label)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.thinMaterial)
                        .clipShape(Capsule())
                }
            }
        }
        .overlay(alignment: .topTrailing) {
            VStack(spacing: 8) {
                Button {
                    centerMap()
                } label: {
                    Image(systemName: "location.fill")
                        .frame(width: Constants.controlSize.width, height: Constants.controlSize.height)
                        .background(.thinMaterial)
                        .clipShape(Circle())
                }

                Button {
                    zoomIn()
                } label: {
                    Image(systemName: "plus")
                        .frame(width: Constants.controlSize.width, height: Constants.controlSize.height)
                        .background(.thinMaterial)
                        .clipShape(Circle())
                }

                Button {
                    zoomOut()
                } label: {
                    Image(systemName: "minus")
                        .frame(width: Constants.controlSize.width, height: Constants.controlSize.height)
                        .background(.thinMaterial)
                        .clipShape(Circle())
                }
            }
            .padding(12)
        }
    }

    private func centerMap() {
        updateCamera(
            center: coordinate,
            latitudeDelta: latitudeDelta,
            longitudeDelta: longitudeDelta
        )
    }

    private func zoomIn() {
        latitudeDelta = max(latitudeDelta / 2, Constants.minDelta)
        longitudeDelta = max(longitudeDelta / 2, Constants.minDelta)

        updateCamera(
            center: coordinate,
            latitudeDelta: latitudeDelta,
            longitudeDelta: longitudeDelta
        )
    }

    private func zoomOut() {
        latitudeDelta = min(latitudeDelta * 2, Constants.maxDelta)
        longitudeDelta = min(longitudeDelta * 2, Constants.maxDelta)

        updateCamera(
            center: coordinate,
            latitudeDelta: latitudeDelta,
            longitudeDelta: longitudeDelta
        )
    }

    private func updateCamera(
        center: CLLocationCoordinate2D,
        latitudeDelta: Double,
        longitudeDelta: Double
    ) {
        withAnimation {
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: center,
                    span: MKCoordinateSpan(
                        latitudeDelta: latitudeDelta,
                        longitudeDelta: longitudeDelta
                    )
                )
            )
        }
    }
}

// MARK: Constants

private enum Constants {
    static let initialDelta = 0.05
    static let minDelta = 0.002
    static let maxDelta = 1.0
    static let controlSize = CGSize(width: 36, height: 36)
}
