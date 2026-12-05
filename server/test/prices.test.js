import { describe, test } from "node:test";
import assert from "node:assert/strict";
import { unitPrice } from "../src/prices.js";

// describe() makes a test suite: the JUnit report needs one around its tests.
describe("prices", () => {
  test("a member's latte: 6000, 20% off, then 10% tax", () => {
    assert.equal(unitPrice(6000, true), 5280);
  });

  test("a latte for someone who is not a member: 6000 plus 10% tax", () => {
    assert.equal(unitPrice(6000, false), 6600);
  });
});
