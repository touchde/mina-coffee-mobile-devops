# Mina Coffee: Mobile DevOps

The real product of the Mobile DevOps book: a GraphQL server for Mina Coffee's menu and orders, and the apps that order from it. Every pipeline in the book runs here on GitHub Actions.

| Folder          | What it is                                      | Arrives in   |
| --------------- | ----------------------------------------------- | ------------ |
| `server/`       | The GraphQL API: menu, prices, orders (Node.js) | Lesson 1     |
| `flutter/`      | The ordering app for Android and iOS (Flutter)  | Lesson 1     |
| `android/`      | A native Android app (Kotlin, Jetpack Compose)  | Lesson 9     |
| `ios/`          | A native iOS app (Swift, SwiftUI)               | Lesson 9     |
| `react-native/` | A React Native app (TypeScript, Expo)           | Lesson 10    |
| `.github/`      | The workflows that build, test, sign, and ship  | Every lesson |

The tag `lesson-N` is the repository as lesson N of the book leaves it: `git checkout lesson-1`.

## Run it

```sh
cd server && npm install && npm start          # http://localhost:4000/graphql
cd flutter && flutter run --flavor dev --dart-define-from-file=config/dev.json   # Android emulator
cd flutter && flutter run                      # iOS simulator: the server is on localhost
```

Prices are whole riel: latte 6000, mocha 6500, Americano 5000, green tea and jasmine tea 4500, croissant 4000. Members get 20% off, then 10% tax.
