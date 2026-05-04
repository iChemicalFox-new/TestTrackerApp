# Features

TestTrackerApp - is a small offline-first iOS tracker app built with SwiftUI, SwiftData, MapKit, Keychain, and the Navixy API.

Includes:
- Login with Navixy demo credentials
- Session hash persistence in Keychain
- Tracker list loading from `tracker/list`
- Tracker state loading from `tracker/get_states`
- SwiftData as the local source of truth
- Offline-first behavior: cached trackers are shown first, network refresh updates local storage
- Tracker details screen with model, device ID, coordinates, heading, and connection state
- MapKit map for the selected tracker
- Marker label and heading-based marker rotation
- Polling for the selected tracker state every 10 seconds
- Lifecycle-aware polling: polling runs only while the scene is active and stops when the screen disappears
- HTTP request/response logging with sensitive values masked



# Architecture

The app uses a lightweight SwiftUI architecture with an offline-first data flow.

```text
View
 ⬇️ user actions / state rendering
ViewModel
 ⬇️ starts refresh / reads local data
TrackerSyncService
 ├─ APIManager ▶️ NetworkManager ▶️ Navixy API
 └─ SwiftData Storage
 ⬇️ writes refreshed data
SwiftData Storage
 ⬇️ source of truth for UI
ViewModel
 ⬇️ maps entities to UI items
View
```

## Network 

### Network Layer

The network layer is kept generic and API-agnostic. `NetworkManager` accepts a prepared `URLRequest`, logs the request and response, validates that the response is an `HTTPURLResponse`, checks for a successful 2xx status code, and returns raw `Data` to the API layer.

Networking is hidden behind the `Networking` protocol, which makes it possible to replace the real network client with a mock implementation in tests. `NetworkError` provides localized errors for invalid responses, non-success HTTP status codes, and decoding failures.

### HTTP Logging

The app logs all outgoing requests and incoming responses using a dedicated `NetworkLogger`. `ConsoleNetworkLogger` prints request method, URL, headers, body, response status code, and response body.

Sensitive request/response values are masked before printing. The logger replaces `password` and `hash` JSON fields with `***`, so demo credentials and Navixy session hashes are not exposed in plain text.

### API Layer

`APIManager` provides a typed interface for the Navixy API. It handles authentication, tracker list loading, tracker state loading, and session management. The session hash is not stored in memory only; it is persisted through the `SessionStoring` abstraction and reused between app launches.

The API layer depends on a generic `Networking` protocol and uses `NavixyRequestBuilder` to create requests. This keeps HTTP transport, request construction, session storage, and response decoding separated.

Navixy-specific backend errors are parsed at the API layer. If the backend returns `success: false`, the response is converted into `APIError.backend(code:description:)`, while HTTP-level failures remain handled by the network layer.

### Request Building

`NavixyRequestBuilder` is responsible for constructing Navixy API requests. It combines the configured base URL with an `APIEndpoint`, sets the HTTP method and JSON content type, and encodes request bodies using `snake_case` keys required by the API.

Endpoint paths are defined in the `APIEndpoint` enum and kept close to the request builder, while the generic network layer only receives already prepared `URLRequest` values.

### API DTO Models

The app uses lightweight `Codable` DTOs to represent Navixy API requests and responses. Request models are encoded with `convertToSnakeCase`, while response models are decoded with `convertFromSnakeCase`, matching the Navixy API naming convention.

Network DTOs are kept separate from SwiftData entities. The sync layer maps `TrackerDTO` and `TrackerStateDTO` into local persistent models, so the UI reads from local storage rather than directly from API responses.



## Storage

### Local Storage

SwiftData is used as the local persistence layer and the source of truth for the UI. The app stores tracker metadata in `TrackerEntity` and the latest tracker state in `TrackerStateEntity`.

`TrackerEntity` contains data received from `tracker/list`, including tracker label and device source information such as model and device ID. `TrackerStateEntity` contains data received from `tracker/get_states`, including latitude, longitude, speed, heading, connection status, and movement status.

The UI reads from SwiftData, while network refreshes update the local database. This supports the offline-first requirement: cached data can be displayed immediately, and fresh API data is synchronized into local storage.

### Session Storage

The app stores the Navixy session hash in Keychain instead of keeping it only in memory. This allows the app to reuse an existing session between launches and avoid calling `user/auth` on every startup.

Keychain access is wrapped in a small `KeychainStorage` helper that supports saving, reading, and deleting string values, and maps `OSStatus` results into typed `KeychainError` values. `KeychainSessionStore` implements the `SessionStoring` protocol and provides a focused interface for working with the Navixy session hash.

The stored Keychain item uses `kSecAttrAccessibleWhenUnlocked`, so the session is available only while the device is unlocked.



## ViewModel

### Login Flow

`LoginViewModel` manages the authentication screen state using Swift Observation. Demo credentials are prefilled from `AppConfig`, while authentication is performed through `APIManager`.

On successful login, the API layer stores the Navixy session hash in Keychain and the view model notifies the root flow through an `onLoginSuccess` callback. The view model keeps navigation decisions outside of the login screen and only exposes UI state such as loading, form values, and user-friendly error messages.

Backend authentication errors are converted into a readable message (`Wrong login or password.`), while network and unexpected errors are handled separately.

### Root Flow

`RootViewModel` controls the top-level application route. On startup, it checks whether a Navixy session hash exists in `SessionStoring`. If a session is available, the app opens the tracker list; otherwise, it shows the login screen.

The root flow does not depend on the API layer directly. It only works with the session storage abstraction, which keeps routing independent from networking details. After a successful login, the route switches to the tracker list. Logout clears the stored session hash and returns the user to the login screen.

### Tracker List View Model

`TrackerListViewModel` manages the tracker list screen state using Swift Observation. It follows the offline-first flow: on load, cached tracker data is read from SwiftData first, then a network refresh is started through `TrackerSyncService`.

The view model does not communicate with the API layer directly. Instead, synchronization is delegated to `TrackerSyncService`, which updates the local SwiftData store. After synchronization, the view model reads the latest local data and maps SwiftData entities into lightweight `TrackerItem` values used by the UI.

This keeps the UI state simple while preserving the requirement that local storage remains the source of truth.



## View

### Root View

`RootView` is the top-level SwiftUI entry point for the authenticated flow. It observes `RootViewModel` and switches between the login screen and the tracker list based on the current route.

Navigation decisions are kept outside of feature views. `LoginView` only reports a successful login, while `TrackerListView` only reports a logout action. `RootViewModel` owns the session-based routing decision and updates the visible screen accordingly.

### Login Screen

`LoginView` is a lightweight SwiftUI screen backed by `LoginViewModel`. It displays prefilled demo credentials, handles form input, shows loading and validation states, and presents user-friendly authentication errors.

The view itself does not perform authentication or manage navigation. It only forwards the login action to the view model, keeping UI rendering separate from the authentication flow.

### Tracker List Screen

`TrackerListView` displays the locally stored tracker list and provides pull-to-refresh support. The screen creates `TrackerListViewModel` using the SwiftData `ModelContext` from the environment, while the view model handles loading cached data and synchronizing fresh data through the sync layer.

The list screen does not know about the API client directly. It renders tracker items, shows screen-level errors, allows manual refresh, and reports logout actions back to the root flow through a closure.

### Tracker Details and Map

`TrackerDetailView` displays locally stored tracker metadata and the latest tracker state from SwiftData. The screen shows the tracker label, model, device ID, latitude, longitude, heading, and a MapKit map for the selected tracker.

The detail screen also implements polling for the selected tracker by periodically calling `tracker/get_states` through the sync layer. Polling runs only while the scene is active and is automatically cancelled by SwiftUI when the screen disappears.

`TrackerLocationMapView` renders the selected tracker as a MapKit annotation with the tracker label. The marker icon is rotated using the tracker heading when available. The map provides manual controls for centering the camera on the tracker and zooming in or out.



Network connectivity errors are handled gracefully. When refresh fails because the device is offline, the app keeps showing cached SwiftData content and displays a non-blocking warning instead of replacing the list.

