import { describe, test } from "node:test";
import assert from "node:assert/strict";
import { makeApp } from "../src/app.js";

// Apps stay installed for months after a new version is out. These are the exact requests of
// released app versions, copied from flutter/lib/api.dart at their tags: a server change that
// fails one of these tests breaks that version on every phone that still has it.
const tokenSecret = "test-secret-test-secret-test-secret";

async function graphql(app, query, variables, token) {
  const headers = { "content-type": "application/json" };
  if (token) headers.authorization = `Bearer ${token}`;
  const response = await app.fetch("http://test/graphql", {
    method: "POST",
    headers,
    body: JSON.stringify({ query, variables }),
  });
  return response.json();
}

describe("requests of app 0.2 (flutter-v0.2.1)", () => {
  const app = makeApp({ tokenSecret });

  test("the menu", async () => {
    const { data, errors } = await graphql(app, "{ menu { id name price } }");
    assert.equal(errors, undefined);
    assert.deepEqual(data.menu[0], { id: "latte", name: "Latte", price: 6000 });
  });

  test("signing in, then ordering and the history", async () => {
    const signIn = await graphql(
      app,
      `
        mutation ($phone: String!, $pin: String!) {
          signIn(phone: $phone, pin: $pin) {
            token
            member {
              name
            }
          }
        }
      `,
      { phone: "012345678", pin: "2468" },
    );
    assert.equal(signIn.errors, undefined);
    const token = signIn.data.signIn.token;

    const me = await graphql(app, "{ me { name } }", undefined, token);
    assert.deepEqual(me.data, { me: { name: "Dara" } });

    const order = await graphql(
      app,
      `
        mutation ($lines: [OrderLineInput!]!) {
          placeOrder(lines: $lines) {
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
      token,
    );
    assert.equal(order.errors, undefined);
    assert.equal(order.data.placeOrder.total, 14080);

    const history = await graphql(
      app,
      "{ myOrders { id total placedAt lines { quantity } } }",
      undefined,
      token,
    );
    assert.equal(history.errors, undefined);
    assert.equal(history.data.myOrders.length, 1);
  });
});
