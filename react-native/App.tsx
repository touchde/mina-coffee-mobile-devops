import { StatusBar } from "expo-status-bar";
import { SafeAreaView } from "react-native";

import { Api } from "./src/api";
import { MenuScreen } from "./src/MenuScreen";
import packageJson from "./package.json";

// The server for this build: EXPO_PUBLIC_ variables are written into the JavaScript bundle when it
// is built. eas.json sets it for each build profile; locally, the server on this computer.
const api = new Api(
  process.env.EXPO_PUBLIC_API_URL ?? "http://localhost:4000/graphql",
  packageJson.version,
);

export default function App() {
  return (
    <SafeAreaView style={{ flex: 1 }}>
      <MenuScreen api={api} />
      <StatusBar style="auto" />
    </SafeAreaView>
  );
}
