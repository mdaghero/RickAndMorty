# Rick & Morty Characters – SwiftUI Feature

## Overview

This project is a SwiftUI implementation of a small feature that lists characters from the public **Rick and Morty** REST API.  It allows the user to search for characters by name, filter by their life status, paginate through multiple pages of results, and view detailed information about a selected character.  The assignment emphasises clean architecture, separation of concerns, dependency injection, and testability.

### Requirements

* iOS 16 or newer (the code is written in Swift 5.9 and SwiftUI).
* Xcode 15 or later to run and build the project.
* No third‑party libraries are used – the only external dependency is the built‑in Combine framework for debouncing user input.

## Architecture

The codebase follows a **Model‑View‑ViewModel (MVVM)** architecture with a small data layer.  Business logic is encapsulated in **view models** and **services**, and the UI layer uses simple SwiftUI views to display state.  This separation enables easy unit testing of logic without rendering views.

### Layers

| Layer          | Responsibilities |
| -------------- | --------------- |
| **Domain (Models & Entities)** | Domain layer containing plain domain entities and value objects used across the UI and business logic, as well as DTOs used for decoding network responses. Examples in the project include `Character` (domain entity), `RMLocationReference` (value object), `CharacterResponse` / `InfoResponse` (DTOs) and supporting types. Files are organised under `RickAndMortySwiftUI/Domain/`.
| **Services**   | Perform network requests and decode the REST API into model types.  The `CharacterService` abstracts away URL construction and parsing.  A `NetworkClient` protocol allows injecting different implementations (e.g. a `URLSession` client in production and a mock client in tests). |
| **View Models** | Hold the observable state for views, coordinate fetching data via services, and expose actions.  The `CharacterListViewModel` manages search, filtering, pagination and error handling.  The `CharacterDetailViewModel` fetches a single character when needed. |
| **Views**      | SwiftUI views observing view models.  They react to published changes and display loading, empty, error or data states.  The list view includes a search bar and status filter, while the detail view shows character fields and a small list of episodes. |

A short note on the Domain layer structure

The project keeps a clear distinction between network DTOs (under `Domain/Data/Models/Responses/`) and domain entities/value objects (under `Domain/Entities/` and `Domain/Enums/`). DTOs (e.g. `CharacterResponse`, `InfoResponse`, `RMLocationReferenceResponse`) are used for decoding JSON and are mapped to domain entities (`Character`, `RMLocationReference`) using mapping helpers (e.g. `toDomain()` methods). This separation keeps decoding concerns isolated from UI and business logic.

### Dependency Injection

Dependency injection is achieved through constructor injection.  The `CharacterListViewModel` receives a `CharacterService` instance through its initializer, and the `CharacterService` in turn receives a `NetworkClient`.  By default, the app injects a `URLSessionNetworkClient` for real network requests.  Tests inject a `MockNetworkClient` to simulate responses without hitting the actual API.  This pattern avoids global singletons and keeps dependencies explicit.

## Running the app

1. Open the project in Xcode (`RickAndMortySwiftUI.xcodeproj` will be generated when opening the directory as an Xcode project).
2. Select an iOS 16 or newer simulator and build & run the `RickAndMortySwiftUIApp` target.
3. Type in the search bar to filter characters by name, or use the segmented control to filter by status (all, alive, dead, unknown).  Scroll to the bottom to load more characters.
4. Tap a character row to view details.  The detail screen fetches the latest character information by ID.

## Testing

The project includes unit tests using **XCTest**.  Tests reside in the `RickAndMortySwiftUITests` target.  Two key areas are tested:

1. **View Model behaviour** – `CharacterListViewModelTests` verifies that search queries and status filters reset pagination, that loading and error states are set correctly, and that debouncing works as expected.
2. **Service decoding and error handling** – `CharacterServiceTests` uses a `MockNetworkClient` to test successful decoding of character lists and the propagation of network or decoding errors without performing real HTTP requests.

To run the tests:

1. Open the project in Xcode.
2. Press **⌘U** or choose **Product → Test**.
3. All tests should pass.  Because a mock client is used, the tests run offline and deterministically.

## Observability and Security

* **Logging** – Network requests and responses are not logged by default to avoid polluting the console.  If additional observability is desired, you can inject a client that logs request URLs and payload sizes.
* **Error handling** – Network errors and decoding failures propagate through the service layer into view models.  The UI displays human‑readable messages and allows retrying failed requests.  At no point does the app crash on malformed data.
* **Security** – No authentication is required for the Rick and Morty API.  The app makes only `GET` requests.  As there is no sensitive user data involved, there are no additional encryption or storage concerns.  If extended to an authenticated API, credentials should be injected securely and kept out of version control.

## Next steps and improvements

Given more time, I would prioritise the following enhancements:

* **Modular Navigation** - Extracting navigation into a separate component would make it easier to handle complex flows (e.g. deep links) and avoid coupling between UI and business logic.
* **Error Handling** - Improve error handling by categorizing errors (e.g. network errors, decoding errors) and providing more specific user feedback. Consider implementing a global error handler. 
* **Introduce additional layers** - (useCases [protocols for individual operations] - Repository [encapsulate data access and decide between network/local sources] - DataSources [protocol to describe the available fetchers and a RemoteDataSource implementation that builds URLs]).
* **UI polishing** – Add nicer loading placeholders (e.g. redacted skeleton views) and improved error/empty states.  Use cached images (with a custom caching layer) to improve performance and reduce network usage.
* **Offline support** – Persist recently fetched characters to disk and serve cached data when offline [cache - userSessionData]. 
* **Accessibility** – Provide VoiceOver descriptions for images and labels, and ensure the colour scheme meets accessibility contrast guidelines.
* **Deeper testing** – Add UI tests for user interactions (search, filter, pagination) and snapshot tests for SwiftUI views. Organize tests into separate folders (Clean principles too) for better maintainability.

---

### API citation

The project uses the public Rick and Morty REST API.  The API returns character fields such as `id`, `name`, `status`, `species`, `type`, `gender`, `origin`, `location`, `image`, `episode`, `url` and `created`【905291690224570†L211-L225】.  Filtering can be done via query parameters like `name` and `status` (alive, dead or unknown)【905291690224570†L360-L371】.  For pagination, the API returns an `info` object with `count`, `pages`, `next` and `prev` links【905291690224570†L229-L265】.
