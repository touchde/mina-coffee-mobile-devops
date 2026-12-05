import { describe, test } from "node:test";
import assert from "node:assert/strict";
import { signToken, verifyToken } from "../src/tokens.js";

const secret = "test-secret-test-secret-test-secret";
const now = Date.UTC(2026, 11, 5); // 5 December 2026

describe("tokens", () => {
  test("a token gives back the member it was made for", () => {
    assert.equal(verifyToken(signToken("M-001", secret, now), secret, now), "M-001");
  });

  test("another secret cannot read it", () => {
    assert.equal(verifyToken(signToken("M-001", secret, now), "another-secret", now), null);
  });

  test("it expires after 30 days", () => {
    const token = signToken("M-001", secret, now);
    const day = 24 * 60 * 60 * 1000;
    assert.equal(verifyToken(token, secret, now + 29 * day), "M-001");
    assert.equal(verifyToken(token, secret, now + 31 * day), null);
  });

  test("text that is not a token is refused", () => {
    assert.equal(verifyToken("not-a-token", secret, now), null);
  });
});
