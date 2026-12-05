import { describe, test } from "node:test";
import assert from "node:assert/strict";
import { releaseHealth } from "../src/health.js";

const line = (entry) => JSON.stringify({ time: "2026-12-05T13:00:00.000Z", ...entry });

describe("release health", () => {
  test("counts requests, failures, and app errors per version", () => {
    const log = [
      "Mina Coffee API on http://localhost:4000/graphql",
      ...Array(6).fill(line({ type: "request", app: "0.3.0", ok: true })),
      ...Array(4).fill(line({ type: "request", app: "0.4.0 (52)", ok: true })),
      ...Array(2).fill(line({ type: "request", app: "0.4.0 (52)", ok: false, error: "x" })),
      line({ type: "app-error", app: "0.4.0 (52)", message: "Bad state" }),
    ].join("\n");
    assert.deepEqual(releaseHealth(log), [
      { app: "0.3.0", requests: 6, failed: 0, appErrors: 0, healthy: true },
      { app: "0.4.0 (52)", requests: 6, failed: 2, appErrors: 1, healthy: false },
    ]);
  });

  test("a version with few requests is not judged yet", () => {
    const log = line({ type: "request", app: "0.4.1 (55)", ok: false, error: "x" });
    assert.equal(releaseHealth(log)[0].healthy, true);
  });
});
