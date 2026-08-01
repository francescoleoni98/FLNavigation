<div align="center">
  <img width="150" height="150" src="/Assets/icon.png" alt="FLNavigation Logo">
  <h1><b>FLNavigation</b></h1>
  <p>
		FLNavigation is a lightweight and modern Swift package that simplifies navigation management in SwiftUI applications. Built with clarity and flexibility in mind, FLNavigation enables clean and scalable routing.
    <br>
  </p>
</div>

<p align="center">
	<img src="https://img.shields.io/badge/SPM-Compatible-success.svg" alt="SPM Compatible">
	<img src="https://img.shields.io/badge/iOS-16+-blue.svg" alt="iOS 16+">
	<img src="https://img.shields.io/badge/macOS-13+-lightgrey.svg" alt="macOS 13+">
	<img src="https://img.shields.io/badge/visionOS-1+-purple.svg" alt="visionOS 1+">
	<img src="https://img.shields.io/badge/watchOS-9+-green.svg" alt="watchOS 9+">
	<img src="https://img.shields.io/badge/tvOS-16+-orange.svg" alt="tvOS 16+">
</p>

<div align="center">
  <h3><b>Apps Using FLNavigation</b></h3>

  <div align="center">
		<a href="https://apps.apple.com/us/app/brain-dump-notes-writing/id6448230631" target="_blank">
			<img src="/Assets/brain-dump.png" alt="Brain Dump app" width="44" height="44" style="border-radius: 16px; border: 1px solid #C8C8C8;">
		</a>
	</div>
</div>

<p align="center" style="margin-top: 20px">
  <em>Are you using FLNavigation in your app? <a href="mailto:leonifrancesco98@gmail.com">Tell me</a>!</em>
</p>

## Installation

FLNavigation is distributed using the Swift Package Manager (SPM).

### Using Xcode

1. Go to your project’s settings.
2. Select the `Package Dependencies` tab.
3. Click the `+` button.
4. Enter the URL of the FLNavigation repository: https://github.com/francescoleoni98/FLNavigation.git
5. Choose the latest version and add the package to your project.

### Using `Package.swift`

```swift
dependencies: [
  .package(url: "https://github.com/francescoleoni98/FLNavigation.git", from: "2.0.0")
]
```

Then add "FLNavigation" to the dependencies of your target.

## Supported actions

| Action          | Description                                  | Example                                         |
|-----------------|----------------------------------------------|-------------------------------------------------|
| `present(_:)`   | Presents a new screen                        | `navigation(.present(AppScreen.onboarding))`    |
| `push(_:)`      | Pushes a new screen onto the navigation stack| `navigation(.push(AppScreen.detail(id: 1)))`             |
| `pop`           | Pops the top screen off the navigation stack | `navigation(.pop)`                              |
| `popToRoot`     | Pops all screens and returns to the root     | `navigation(.popToRoot)`                        |
| `setScreens(_:)`| Replaces the entire navigation stack         | `navigation(.setScreens([AppScreen.onboarding])`|
| `dismiss`       | Dismisses the current screen                 | `navigation(.dismiss)`                          |

## Usage

**Note:** FLNavigation manages the creation of `NavigationStack`, so to ensure it works correctly, you must remove any instances of `NavigationView` or `NavigationStack` from the `Views` you declare as `ModalScreen`.

### Import

```swift
import FLNavigation
```

### Declare your screens

```swift
enum AppScreen: ModalScreen {
	
  case onboarding
  case home(tab: Int)
	
  var style: ModalStyle {
    switch self {
    case .onboarding:
      return .modal
			
    default:
      return .fullScreen
    }
  }
}
```

Then in your `MainApp`:

```swift
@main
struct MainApp: App {

  var screen: some View {
    ContentView()
      .showScreen { screen in
        switch screen {
          case let appScreen as AppScreen:
            buildAppScreen(appScreen)
				  
          default:
            EmptyView()
        }
      }
  }
  
  @ViewBuilder
  func buildAppScreen(_ screen: AppScreen) -> some View {
    switch screen {
    case .onboarding:
      Onboarding()
    
    // [...]
  }
}
```

### Navigate

```swift
struct ContentView: View {

  @Environment(\.navigation) var navigation

  var body: some View {
    Button("Push") {
      navigation(.push(AppScreen.home(tab: 1)
    }
  }
}
```

#### Using `NavigationPush` component

```swift
struct ContentView: View {

  var body: some View {
    NavigationPush(AppScreen.home(tab: 1)) {
      Text("Push")
    }
  }
}
```

#### Check which screen is being displayed

`\.screen` reports the `ModalScreen` the current view was built from, whether it was pushed or presented. It is `nil` in the root view, since the root is not a `ModalScreen`. Cast it to your own screen type to read its associated values.

```swift
struct Home: View {

  @Environment(\.screen) var screen

  var body: some View {
    if case .home(let tab) = screen as? AppScreen {
      Text("Tab \(tab)")
    }
  }
}
```

#### Observe which screen is presented

`\.presentedScreen` reports what the current level is presenting, or `nil` when it is presenting nothing. It covers presentations only — `push` never affects it. The value is `Equatable`, so it can be observed with `onChange(of:)`.

```swift
struct ContentView: View {

  @Environment(\.presentedScreen) var presentedScreen

  var body: some View {
    Text(presentedScreen == nil ? "Nothing presented" : "Presenting")
      .onChange(of: presentedScreen) { presented in
        guard let presented else {
          print("Dismissed")
          return
        }

        print("Presented \(presented.screen.displayName) as \(presented.style)")
      }
  }
}
```

`PresentedScreen` exposes the `screen` itself, its `style` (`.modal` or `.fullScreen`), and a stable `id` for the presentation. Note the scoping: a pushed screen shares its presenter's value, while a *presented* screen sees `nil` until it presents something itself.

## Author

**Francesco Leoni**  
iOS Developer & SwiftUI Enthusiast

- [GitHub](https://github.com/francescoleoni98)
- [Twitter](https://twitter.com/franceleonidev)
- [LinkedIn](https://it.linkedin.com/in/francescoleoni1998)
- [Website](https://leonifrancesco.com)
- [Apps](https://apps.apple.com/it/developer/francesco-leoni/id1484190257)

If you find this package helpful, feel free to ⭐️ the repo and share feedback!
