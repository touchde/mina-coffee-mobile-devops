import { describe, test } from "node:test";
import assert from "node:assert/strict";
import { makeApp } from "../src/app.js";

// Send one GraphQL request to the server without opening a port.
async function graphql(app, query, variables) {
  const response = await app.fetch("http://test/graphql", {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({ query, variables }),
  });
  return response.json();
}

// describe() makes a test suite: the JUnit report needs one around its tests.
describe("the GraphQL API", () => {
  test("the menu has six items", async () => {
    const { data } = await graphql(makeApp(), "{ menu { id price } }");
    assert.equal(data.menu.length, 6);
    assert.deepEqual(data.menu[0], { id: "latte", price: 6000 });
  });

  test("a member's order of two lattes and a croissant", async () => {
    const { data } = await graphql(
      makeApp(),
      `
        mutation ($lines: [OrderLineInput!]!) {
          placeOrder(customer: "Dara", member: true, lines: $lines) {
            id
            total
          }
        }
      `,
      {
        lines: [
          { itemId: "latte", quantity: 2 },
          { itemId: "croissant", quantity: 1 },
        ],
      },
    );
    // 2 × 5280 + 3520
    assert.deepEqual(data.placeOrder, { id: "ORD-1001", total: 14080 });
  });

  test("an unknown item is an error", async () => {
    const { errors } = await graphql(makeApp(), '{ price(itemId: "pizza", member: false) }');
    assert.equal(errors[0].message, 'No menu item "pizza"');
  });

  test("the API reports the members' discount in percent", async () => {
    const { data } = await graphql(makeApp(), "{ memberDiscount }");
    assert.equal(data.memberDiscount, 20);
  });

  test("an order says when it is ready: 3 minutes per item", async () => {
    const { data } = await graphql(
      makeApp(),
      `
        mutation ($lines: [OrderLineInput!]!) {
          placeOrder(customer: "Sophea", member: false, lines: $lines) {
            readyInMinutes
          }
        }
      `,
      {
        lines: [
          { itemId: "latte", quantity: 2 },
          { itemId: "croissant", quantity: 1 },
        ],
      },
    );
    assert.equal(data.placeOrder.readyInMinutes, 9);
  });
});
