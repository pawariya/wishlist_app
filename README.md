# My Wishlist

My Wishlist is a native iPhone app for saving products and organizing them into lists. This version is a working skeleton: you can create a local account, switch between wishlists, add products, and remove them. The data stays on the device.

## Tech stack

| Piece | What it is | What it does here |
| --- | --- | --- |
| Swift | Apple's programming language | All of the app code is Swift. |
| SwiftUI | Apple's UI framework | Builds the screens, buttons, forms, and product grid. |
| Observation | Swift's state system | `WishlistStore` is marked `@Observable`, so screens refresh when the data changes. |
| Foundation | Apple's base library | Provides `UUID`, `JSONEncoder`, `JSONDecoder`, and `UserDefaults`. |
| UserDefaults | On-device key-value storage | Saves the signed-in user and wishlists as JSON on the phone. |
| XCTest / XCUITest | Apple's test frameworks | Drives the Simulator through sign-in, adding a product, and creating a list. |
| Xcode | Apple's IDE | Opens, builds, and runs the project. |

The app targets iOS 18 and later. There is no backend, database server, or network login yet.

## How the app is organized

```
MyWishlistApp
    └── WishlistStore          shared app data
            └── ContentView    chooses the screen
                    ├── LoginView
                    └── BoardView
                            ├── AddProductView
                            └── NewWishlistView
```

`MyWishlistApp` creates one `WishlistStore` and hands it to every screen. The screens read that store and call its functions. They do not save data themselves.

## What each part does

### App entry

- `ios/MyWishlist/MyWishlistApp.swift`  
  Starts the app, creates the store, and shows `ContentView`.

- `ios/MyWishlist/ContentView.swift`  
  Shows `LoginView` when nobody is signed in, and `BoardView` after sign-in.

### Data

- `ios/MyWishlist/Models.swift`  
  Defines the shapes of the data:
  - `Product`: name, price, product link, and image link
  - `Wishlist`: a named list of products
  - `User`: name and email
  - `AppState`: the full saved snapshot

- `ios/MyWishlist/WishlistStore.swift`  
  Holds the live data and is the only place that changes it. It can sign in, sign out, switch lists, add a list, add a product, and remove a product. After each change it writes the snapshot to `UserDefaults`. On launch it loads that snapshot, or starts with one empty list named `My Wishlist`.

### Screens

- `ios/MyWishlist/LoginView.swift`  
  Create-account and sign-in form. Name, email, and password are required to continue. This is local only: the password is not stored, and there is no server check.

- `ios/MyWishlist/BoardView.swift`  
  The main wishlist screen. It shows the plus menu, wishlist tabs, sign out, and a two-column product grid. An empty list shows a short prompt. Each product can be removed, and a product link opens in the browser.

- `ios/MyWishlist/AddProductView.swift`  
  A sheet for adding a product to the current list. Name is required. Price, product link, and image link are optional.

- `ios/MyWishlist/NewWishlistView.swift`  
  A sheet for creating another list, such as a gift list. The new list becomes the active tab.

### Project and tests

- `ios/MyWishlist.xcodeproj`  
  The Xcode project. It tells Xcode which files belong to the app and the UI tests.

- `ios/MyWishlist/Assets.xcassets`  
  Asset catalog for the app icon.

- `ios/MyWishlistUITests/WishlistFlowTests.swift`  
  A Simulator test that creates an account, adds a product, creates a second list, switches back, and signs out.

## Run it

1. Open `ios/MyWishlist.xcodeproj` in Xcode.
2. Choose an iPhone simulator.
3. Press Run.

To run the UI test from the project folder:

```bash
xcodebuild -project ios/MyWishlist.xcodeproj -scheme MyWishlist -destination 'platform=iOS Simulator,name=iPhone 17' test
```

## What is not built yet

- Real accounts or password checking
- Sync across devices
- Share links
- Pulling a product name, price, or image from a pasted URL
