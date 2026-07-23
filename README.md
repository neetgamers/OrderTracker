# Architecture & Engineering Decisions

## Why MVVM + TCA?

When reviewing The Composable Architecture (TCA) and seeing how heavily it relies on **Reducers**, it immediately reminded me of working with **Redux** back when I helped build the web app at **WORK[etc]** using Angular 2. Having used unidirectional data flow patterns before, I wanted to leverage that structure here rather than sticking purely to traditional MVVM.

While TCA usually binds straight to SwiftUI or Views, I wrapped the TCA Store in a dedicated `ViewModel` to bridge it cleanly into UIKit. This gave us three key advantages for an enterprise codebase:

* **Complete UI Isolation:** UIKit `ViewController`s stay totally agnostic of TCA macros, Actions, or Reducers. They simply subscribe to standard Combine publishers.
* **Strict, Deterministic State:** Business logic and state mutations live exclusively inside pure, testable Reducers.
* **Algebraic UI State:** Using an explicit `ViewState` enum (`idle`, `loading`, `empty`, `success`, `error`) makes invalid UI states mathematically impossible.

---

## Code Structure Overview

* **Mock Data:** Bundled local JSON payload.
* **Domain & Reducers:** Pure TCA setup (`ObservableState`, `Action`, `@Dependency`).
* **ViewModels (The Bridge):** Hold the `Store` and expose clean Combine APIs to UIKit.
* **View Controllers (UIKit):** Pure layout and binding logic—zero business rules.
* **Tests:** Exhaustive state transition tests and JSON decoding validation.

---

## Technical Deep Dive

### 1. Domain vs. UI Models
To keep raw networking logic out of the UI, `OrderClient` handles the raw domain models while the Reducer processes them into display-ready state. The view controller only ever sees clean `ViewState` data.

**How this handles API changes:**  
If the backend changes radically tomorrow (e.g., splitting `customerName` into `firstName` and `lastName` or changing date payloads), the UI doesn't break. We update `Codable` mapping inside `OrderClient` and transform the data inside the Reducer. The entire UIKit layer remains untouched.

### 2. Testability & Trade-offs
To make testing fast and reliable, I made a few deliberate design choices:
* **Isolated Reducers:** Logic for loading, state transitions, and filtering lives inside `@Reducer` without any UIKit imports.
* **Dependency Injection:** Injecting `OrderClient` via TCA’s `@Dependency` system lets us swap live network calls for mock data instantly in unit tests.
* **Exhaustive Assertions:** TCA’s `TestStore` forces us to verify every single state mutation. If a side effect touches state unexpectedly, the test fails.

**The Trade-offs:**  
Wrapping TCA in ViewModels adds pass-through boilerplate compared to using TCA directly. It also introduces a learning curve—TCA brings macro overhead and requires the team to buy into strict unidirectional data flow.

### 3. Handling Schema Changes Safely
If a new status like `.cancelled` gets added:
1. Add `cancelled = "CANCELLED"` to `OrderStatus`.
2. Add a sample cancelled order to `orders.json`.
3. Update `OrderDetailViewController.updateIcon(for:)` to handle `.cancelled` with an SF Symbol.

Because Swift enums are exhaustive, missing a `switch` case triggers an immediate **compiler error**. The compiler does the heavy lifting to ensure nothing gets missed across the codebase.

---

## Testing Strategy

* **What’s Covered:**  
  * **Core Logic (`OrderListFeatureTests`):** Exhaustive state verification via `TestStore` ensuring transitions (`loading` -> `success`, filtering empty states) perform predictably.
  * **Data Layer (`OrderClientTests`):** Tests proving `liveValue` parses local JSON payload properly and handles strict ISO-8601 date decoding correctly.
* **What’s Intentionally Excluded:**  
  * UIKit mechanics (`viewDidLoad`, table view delegate methods, or Auto Layout). Testing built-in framework behavior creates brittle tests. Snapshot testing (`swift-snapshot-testing`) is a better tool for visual regressions.
* **How Testing Shaped the Design:**  
  * The need for fast, deterministic tests dictated using `@Dependency` over static singletons like `URLSession.shared`.
  * Isolating business logic from heavy view hierarchies led directly to the MVVM-TCA bridge pattern.

---

## Pragmatic Trade-offs & Next Steps

* **Current Simplifications:**  
  * **UI Polish:** Kept layout minimal using standard `UITableView` and `UISegmentedControl` components to prioritize showing core architecture over custom visual flair.
  * **Error Handling:** Currently mapped to basic user-facing `String` messages.
  * **Routing:** Simple navigation pushes directly from `OrderListViewController`.

* **What I’d Refactor Next:**  
  1. Extract routing into a dedicated **Coordinator** pattern or adopt TCA’s `StackState`.
  2. Swap out `UITableView.reloadData()` for `UITableViewDiffableDataSource` to get smooth, built-in animations during list filtering.

---

## Production Readiness Checklist

Before shipping to production, I’d prioritize:

* **Offline Capabilities:** Add a local persistent layer (SwiftData/CoreData). `OrderClient` populates the database from the network, and the rest of the app observes local storage.
* **Structured Error Handling:** Convert string errors into an `AppError` enum (`.networkTimeout`, `.unauthorized`, `.decodingFailed`) paired with retry UI actions and non-blocking toast banners.
* **CI/CD Pipeline:** Set up GitHub Actions to run `swiftlint`, execute `xcodebuild` test suites, and trigger automated snapshot tests on PRs.
* **Paginated Fetching:** Support cursor-based pagination in `OrderClient` for large datasets when scrolling near the bottom of table views.
* **Accessibility:** Add clear `accessibilityLabel`, `accessibilityValue`, and `accessibilityTraits` attributes (e.g., mapping status icons to VoiceOver strings like *"Status: Delivered"*). Ensure layout constraints gracefully handle Dynamic Type scaling.

---

## Real-Time Map Tracking Architecture

If I were asked to add real-time driver tracking while keeping map SDK dependencies isolated:

1. **Real-time Pipeline:** Add `streamDriverLocation(orderId:) -> AsyncStream<CLLocationCoordinate2D>` to our dependencies. The Reducer listens to this stream in an `.run` effect and updates a `driverLocation` state property.
2. **SDK Isolation:** Wrap `MKMapView` (or Google Maps) in a clean wrapper view (e.g., `TrackingMapView`) that only accepts raw `CLLocationCoordinate2D` structs from the ViewModel. The map component stays totally agnostic of "Orders" or "Drivers," keeping it decoupled and testable.
