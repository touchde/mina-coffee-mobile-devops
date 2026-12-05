// Expo's recommended rules for React Native and TypeScript (`npx expo lint`).
const { defineConfig } = require("eslint/config");
const expoConfig = require("eslint-config-expo/flat");

module.exports = defineConfig([expoConfig, { ignores: ["dist/*", "android/*", "ios/*"] }]);
