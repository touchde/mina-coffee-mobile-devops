// A config plugin: `expo prebuild` runs it while it generates the native Android project.
// It lets the app use plain HTTP to localhost only (the server on the computer, through adb
// reverse), like the native Android app; every other address must use HTTPS.
const fs = require("fs");
const path = require("path");
const { withAndroidManifest, withDangerousMod } = require("expo/config-plugins");

const NETWORK_SECURITY_CONFIG = `<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <domain-config cleartextTrafficPermitted="true">
        <domain includeSubdomains="false">localhost</domain>
    </domain-config>
</network-security-config>
`;

module.exports = function withLocalhostCleartext(config) {
  // Write res/xml/network_security_config.xml into the generated project.
  config = withDangerousMod(config, [
    "android",
    async (config) => {
      const folder = path.join(config.modRequest.platformProjectRoot, "app/src/main/res/xml");
      fs.mkdirSync(folder, { recursive: true });
      fs.writeFileSync(path.join(folder, "network_security_config.xml"), NETWORK_SECURITY_CONFIG);
      return config;
    },
  ]);
  // Point the manifest's <application> at it.
  return withAndroidManifest(config, (config) => {
    config.modResults.manifest.application[0].$["android:networkSecurityConfig"] =
      "@xml/network_security_config";
    return config;
  });
};
