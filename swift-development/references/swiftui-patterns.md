# SwiftUI Patterns

## Contents
1. [Observable View Model (iOS 17+)](#observable-view-model-ios-17)
2. [ObservableObject View Model (iOS 13+)](#observableobject-view-model-ios-13)
3. [NavigationStack (iOS 16+)](#navigationstack-ios-16)
4. [Coordinator Pattern](#coordinator-pattern)
5. [NavigationView (iOS 13-15)](#navigationview-ios-13-15)

Mark view models `@MainActor`. In Swift 6 language mode, a view's `.task` calling an async method on a non-isolated, non-Sendable view model is a data-race error. Targets using default MainActor isolation get this implicitly (see [concurrency.md](concurrency.md#swift-62-isolation-settings)).

Networking, persistence, and Keychain live in [architecture.md](architecture.md).

---

## Observable View Model (iOS 17+)

```swift
import SwiftUI

@MainActor
@Observable
final class ItemsViewModel {
    var items: [Item] = []
    var isLoading = false
    var errorMessage: String?

    private let networkService: NetworkService

    init(networkService: NetworkService = .shared) {
        self.networkService = networkService
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }

        do {
            items = try await networkService.fetch([Item].self, from: "/items")
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct ItemsView: View {
    @State private var viewModel = ItemsViewModel()

    var body: some View {
        List(viewModel.items) { item in
            Text(item.name)
        }
        .overlay { if viewModel.isLoading { ProgressView() } }
        .task { await viewModel.load() }
    }
}
```

Own an `@Observable` model with `@State`; pass it to children as a plain property, or `@Bindable` when they need bindings.

---

## ObservableObject View Model (iOS 13+)

```swift
struct User: Codable, Identifiable, Hashable {
    let id: UUID
    var name: String
    var email: String
}

@MainActor
final class UserViewModel: ObservableObject {
    @Published var user: User?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let networkService: NetworkService

    init(networkService: NetworkService = .shared) {
        self.networkService = networkService
    }

    func fetchUser(id: UUID) async {
        isLoading = true
        errorMessage = nil

        do {
            user = try await networkService.fetch(User.self, from: "/users/\(id)")
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}

struct UserView: View {
    @StateObject private var viewModel = UserViewModel()
    let userID: UUID

    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView()
            } else if let user = viewModel.user {
                Text(user.name)
            } else if let error = viewModel.errorMessage {
                Text(error).foregroundStyle(.red)
            }
        }
        .task { await viewModel.fetchUser(id: userID) }
    }
}
```

**Property wrapper rules:**
- `@StateObject` - Own the view model (create it)
- `@ObservedObject` - Receive from parent (don't own)
- `@EnvironmentObject` - App-wide shared state

---

## NavigationStack (iOS 16+)

```swift
enum AppRoute: Hashable {
    case itemDetail(Int)
    case settings
    case profile(User)  // associated values must be Hashable
}

struct AppView: View {
    @State private var navigationPath = NavigationPath()

    var body: some View {
        NavigationStack(path: $navigationPath) {
            HomeView(path: $navigationPath)
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .itemDetail(let id):
                        ItemDetailView(id: id)
                    case .settings:
                        SettingsView()
                    case .profile(let user):
                        ProfileView(user: user)
                    }
                }
        }
        .onOpenURL { url in
            if url.pathComponents.contains("settings") {
                navigationPath.append(AppRoute.settings)
            }
        }
    }
}

struct HomeView: View {
    @Binding var path: NavigationPath

    var body: some View {
        List {
            // Declarative: pushes the value; the matching navigationDestination renders it
            NavigationLink("Item 42", value: AppRoute.itemDetail(42))

            // Programmatic
            Button("Go to Settings") {
                path.append(AppRoute.settings)
            }
        }
    }
}
```

---

## Coordinator Pattern

```swift
@MainActor
final class NavigationCoordinator: ObservableObject {
    @Published var path = NavigationPath()

    func navigate(to route: AppRoute) {
        path.append(route)
    }

    func pop() {
        if !path.isEmpty {
            path.removeLast()
        }
    }

    func popToRoot() {
        path.removeLast(path.count)
    }
}

// The coordinator is @MainActor, so view models that call it must be too
@MainActor
@Observable
final class HomeViewModel {
    private let coordinator: NavigationCoordinator

    init(coordinator: NavigationCoordinator) {
        self.coordinator = coordinator
    }

    func showDetail(itemID: Int) {
        coordinator.navigate(to: .itemDetail(itemID))
    }
}
```

---

## NavigationView (iOS 13-15)

```swift
struct ContentView: View {
    var body: some View {
        NavigationView {
            List {
                NavigationLink(destination: DetailView()) {
                    Text("Item 1")
                }
            }
            .navigationTitle("Items")
        }
    }
}
```
