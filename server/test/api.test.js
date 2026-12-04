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

  test("a customer's orders, newest first", async () => {
    const app = makeApp();
    const order = `mutation ($customer: String!, $lines: [OrderLineInput!]!) {
      placeOrder(customer: $customer, member: false, lines: $lines) { id }
    }`;
    await graphql(app, order, { customer: "Dara", lines: [{ itemId: "latte", quantity: 1 }] });
    await graphql(app, order, { customer: "Sok", lines: [{ itemId: "mocha", quantity: 1 }] });
    await graphql(app, order, { customer: "Dara", lines: [{ itemId: "croissant", quantity: 2 }] });

    const { data } = await graphql(app, '{ orders(customer: "Dara") { id total placedAt } }');
    assert.deepEqual(
      data.orders.map((o) => [o.id, o.total]),
      [
        ["ORD-1003", 8800],
        ["ORD-1001", 6600],
      ],
    );
    assert.match(data.orders[0].placedAt, /^\d{4}-\d{2}-\d{2}T/);
  });
});
