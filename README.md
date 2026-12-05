# Mina Coffee: Mobile DevOps

The real product of the Mobile DevOps book: a GraphQL server for Mina Coffee's menu and orders, and the apps that order from it. Every pipeline in the book runs here on GitHub Actions.

| Folder          | What it is                                       | Arrives in |
| --------------- | ------------------------------------------------ | ---------- |
| `server/`       | The GraphQL API: menu, prices, orders (Node.js)  | Lesson 1   |
| `flutter/`      | The ordering app for Android and iOS (Flutter)   | Lesson 1   |
| `android/`      | A native Android app (Kotlin, Jetpack Compose)   | Lesson 6   |
| `ios/`          | A native iOS app (Swift, SwiftUI)                | Lesson 6   |
| `react-native/` | A React Native app (TypeScript, Expo)            | Lesson 7   |
| `.github/`      | The workflows that build, test, sign, and ship   | Every lesson |

The tag `lesson-N` is the repository as lesson N of the book leaves it: `git checkout lesson-1`.

## Run it

```sh
export TOKEN_SECRET=$(openssl rand -hex 32)   # signs members' tokens; never commit it
cd server && npm install && npm start          # http://localhost:4000/graphql
cd flutter && flutter run --flavor dev --dart-define-from-file=config/dev.json   # Android emulator: adb reverse tcp:4000 tcp:4000 first
```

Prices are whole riel: latte 6000, mocha 6500, Americano 5000, green tea and jasmine tea 4500, croissant 4000. Members get 20% off, then 10% tax. The example members sign in with phone 012345678 and PIN 2468 (Dara), or 098765432 and PIN 1357 (Sophea).
