import { describe, test } from "node:test";
import assert from "node:assert/strict";
import { loadConfig } from "../src/config.js";
import { makeApp } from "../src/app.js";
import packageJson from "../package.json" with { type: "json" };

const tokenSecret = "test-secret-test-secret-test-secret";

async function graphql(app, query, headers = {}) {
  const response = await app.fetch("http://test/graphql", {
    method: "POST",
    headers: { "content-type": "application/json", ...headers },
    body: JSON.stringify({ query }),
  });
  return response.json();
}

describe("remote configuration and the log", () => {
  test("with no variables set, every flag is on and every version may order", () => {
    assert.deepEqual(loadConfig({}), {
      flags: { savedBasket: true },
      minimumAppVersion: "0.0.0",
    });
  });

  test("the variables turn a flag off and raise the oldest version", () => {
    const config = loadConfig({ FLAG_SAVED_BASKET: "off", MINIMUM_APP_VERSION: "0.4.1" });
    assert.deepEqual(config, { flags: { savedBasket: false }, minimumAppVersion: "0.4.1" });
  });

  test("the app reads the configuration", async () => {
    const config = loadConfig({ FLAG_SAVED_BASKET: "off", MINIMUM_APP_VERSION: "0.4.1" });
    const { data } = await graphql(
      makeApp({ tokenSecret, config }),
      "{ appConfig { flags { name enabled } minimumVersion } }",
    );
    assert.deepEqual(data.appConfig, {
      flags: [{ name: "savedBasket", enabled: false }],
      minimumVersion: "0.4.1",
    });
  });

  test("each request is logged with the app's version and its result", async () => {
    const entries = [];
    const app = makeApp({ tokenSecret, log: (entry) => entries.push(entry) });
    await graphql(app, "{ menu { id } }", { "x-app-version": "0.4.0 (52)" });
    await graphql(app, '{ price(itemId: "tea", member: false) }');
    assert.deepEqual(entries, [
      { type: "request", app: "0.4.0 (52)", ok: true },
      { type: "request", app: "unknown", ok: false, error: 'No menu item "tea"' },
    ]);
  });

  test("an error reported by the app is logged", async () => {
    const entries = [];
    const app = makeApp({ tokenSecret, log: (entry) => entries.push(entry) });
    const { data } = await graphql(app, 'mutation { reportError(message: "Bad state") }', {
      "x-app-version": "0.4.0 (52)",
    });
    assert.deepEqual(data, { reportError: true });
    assert.deepEqual(entries[0], { type: "app-error", app: "0.4.0 (52)", message: "Bad state" });
  });

  test("the server says its version, from package.json", async () => {
    const { data } = await graphql(makeApp({ tokenSecret }), "{ serverVersion }");
    assert.equal(data.serverVersion, packageJson.version);
  });
});
