import { describe, test } from "node:test";
import assert from "node:assert/strict";
import { makeApp } from "../src/app.js";
import { loadConfig } from "../src/config.js";
import { summarize } from "../tools/versions.js";

async function graphql(app, query, headers = {}) {
  const response = await app.fetch("http://test/graphql", {
    method: "POST",
    headers: { "content-type": "application/json", ...headers },
    body: JSON.stringify({ query }),
  });
  return response.json();
}

describe("remote configuration and logs", () => {
  test("flags and the minimum version come from the environment", async () => {
    const config = loadConfig({ FLAG_READY_TIME: "off", MINIMUM_APP_VERSION: "0.5.0" });
    const { data } = await graphql(
      makeApp({ config }),
      "{ appConfig { flags { name enabled } minimumVersion } }",
    );
    assert.deepEqual(data.appConfig, {
      flags: [{ name: "readyTime", enabled: false }],
      minimumVersion: "0.5.0",
    });
  });

  test("each request is logged with the app's version", async () => {
    const entries = [];
    const app = makeApp({ log: (entry) => entries.push(entry) });
    await graphql(app, "{ menu { id } }", { "x-app-version": "0.4.0 (31)" });
    await graphql(app, "{ menu { total } }"); // an old app asking for a field that does not exist
    assert.deepEqual(entries, [
      { type: "request", app: "0.4.0 (31)", ok: true },
      { type: "request", app: "unknown", ok: false },
    ]);
  });

  test("errors the app reports are logged", async () => {
    const entries = [];
    const app = makeApp({ log: (entry) => entries.push(entry) });
    const { data } = await graphql(app, 'mutation { reportError(message: "Bad state") }', {
      "x-app-version": "0.4.0 (31)",
    });
    assert.equal(data.reportError, true);
    assert.deepEqual(entries[0], { type: "app-error", app: "0.4.0 (31)", message: "Bad state" });
  });

  test("the health summary counts requests and errors per version", () => {
    const rows = summarize([
      "Mina Coffee API on http://localhost:4000/graphql",
      '{"type":"request","app":"0.4.0 (31)","ok":true}',
      '{"type":"request","app":"0.4.0 (31)","ok":true}',
      '{"type":"request","app":"unknown","ok":false}',
    ]);
    assert.deepEqual(rows, [
      { app: "0.4.0 (31)", requests: 2, errors: 0, errorRate: 0 },
      { app: "unknown", requests: 1, errors: 1, errorRate: 100 },
    ]);
  });
});
