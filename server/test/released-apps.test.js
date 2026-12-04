import { describe, test } from "node:test";
import assert from "node:assert/strict";
import { makeApp } from "../src/app.js";

// Apps stay installed for years. These are the exact requests of released app versions:
// a server change that breaks one of them breaks that version on every phone that has it.
async function graphql(app, query, variables) {
  const response = await app.fetch("http://test/graphql", {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({ query, variables }),
  });
  return response.json();
}

describe("requests of released apps", () => {
  test("app 0.2: the menu", async () => {
    const { data, errors } = await graphql(makeApp(), "{ menu { id name price } }");
    assert.equal(errors, undefined);
    assert.deepEqual(data.menu[0], { id: "latte", name: "Latte", price: 6000 });
  });

  test("app 0.2: placing an order", async () => {
    const { data, errors } = await graphql(
      makeApp(),
      `
        mutation ($customer: String!, $member: Boolean!, $lines: [OrderLineInput!]!) {
          placeOrder(customer: $customer, member: $member, lines: $lines) {
            id
            total
          }
        }
      `,
      {
        customer: "Dara",
        member: true,
        lines: [
          { itemId: "latte", quantity: 2 },
          { itemId: "croissant", quantity: 1 },
        ],
      },
    );
    assert.equal(errors, undefined);
    assert.deepEqual(data.placeOrder, { id: "ORD-1001", total: 14080 });
  });
});
