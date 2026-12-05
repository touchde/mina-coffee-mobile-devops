import { describe, test } from "node:test";
import assert from "node:assert/strict";
import { makeApp } from "../src/app.js";

// A secret for tests only; the real one is set where the server runs.
const tokenSecret = "test-secret-test-secret-test-secret";

// Send one GraphQL request to the server without opening a port; a token signs the request in.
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

const SIGN_IN = `mutation ($phone: String!, $pin: String!) {
  signIn(phone: $phone, pin: $pin) { token member { name } }
}`;
const ORDER = `mutation ($lines: [OrderLineInput!]!) {
  placeOrder(lines: $lines) { id customer member total }
}`;
const TWO_LATTES_AND_A_CROISSANT = [
  { itemId: "latte", quantity: 2 },
  { itemId: "croissant", quantity: 1 },
];

// Signs Dara in and returns the token.
async function signInDara(app) {
  const { data } = await graphql(app, SIGN_IN, { phone: "012345678", pin: "2468" });
  return data.signIn.token;
}

// describe() makes a test suite: the JUnit report needs one around its tests.
describe("the GraphQL API", () => {
  test("the menu has five items", async () => {
    const { data } = await graphql(makeApp({ tokenSecret }), "{ menu { id price } }");
    assert.equal(data.menu.length, 5);
    assert.deepEqual(data.menu[0], { id: "latte", price: 6000 });
  });

  test("a guest pays the full price", async () => {
    const app = makeApp({ tokenSecret });
    const { data } = await graphql(app, ORDER, { lines: TWO_LATTES_AND_A_CROISSANT });
    // 2 × 6600 + 4400
    assert.deepEqual(data.placeOrder, {
      id: "ORD-1001",
      customer: "Guest",
      member: false,
      total: 17600,
    });
  });

  test("a signed-in member gets 20% off", async () => {
    const app = makeApp({ tokenSecret });
    const token = await signInDara(app);
    const { data } = await graphql(app, ORDER, { lines: TWO_LATTES_AND_A_CROISSANT }, token);
    // 2 × 5280 + 3520
    assert.deepEqual(data.placeOrder, {
      id: "ORD-1001",
      customer: "Dara",
      member: true,
      total: 14080,
    });
  });

  test("an order is ready in 3 minutes per item", async () => {
    const { data } = await graphql(
      makeApp({ tokenSecret }),
      "mutation ($lines: [OrderLineInput!]!) { placeOrder(lines: $lines) { readyInMinutes } }",
      { lines: TWO_LATTES_AND_A_CROISSANT },
    );
    assert.equal(data.placeOrder.readyInMinutes, 9);
  });

  test("a wrong PIN is refused", async () => {
    const { errors } = await graphql(makeApp({ tokenSecret }), SIGN_IN, {
      phone: "012345678",
      pin: "1111",
    });
    assert.equal(errors[0].message, "Wrong phone number or PIN");
  });

  test("a token changed by hand is a guest's", async () => {
    const app = makeApp({ tokenSecret });
    const token = await signInDara(app);
    const forged = "x" + token.slice(1);
    const { data } = await graphql(app, ORDER, { lines: TWO_LATTES_AND_A_CROISSANT }, forged);
    assert.equal(data.placeOrder.total, 17600);
  });

  test("a token signed with another secret is a guest's", async () => {
    const token = await signInDara(makeApp({ tokenSecret: "another-secret-another-secret-12" }));
    const { data } = await graphql(makeApp({ tokenSecret }), "{ me { name } }", {}, token);
    assert.equal(data.me, null);
  });

  test("an unknown item is an error", async () => {
    const { errors } = await graphql(
      makeApp({ tokenSecret }),
      '{ price(itemId: "pizza", member: false) }',
    );
    assert.equal(errors[0].message, 'No menu item "pizza"');
  });

  test("a member's orders, newest first", async () => {
    const app = makeApp({ tokenSecret });
    const dara = await signInDara(app);
    const { data: sophea } = await graphql(app, SIGN_IN, { phone: "098765432", pin: "1357" });
    await graphql(app, ORDER, { lines: [{ itemId: "latte", quantity: 1 }] }, dara);
    await graphql(app, ORDER, { lines: [{ itemId: "mocha", quantity: 1 }] }, sophea.signIn.token);
    await graphql(app, ORDER, { lines: [{ itemId: "croissant", quantity: 2 }] }, dara);

    const { data } = await graphql(app, "{ myOrders { id total placedAt } }", {}, dara);
    assert.deepEqual(
      data.myOrders.map((o) => [o.id, o.total]),
      [
        ["ORD-1003", 7040],
        ["ORD-1001", 5280],
      ],
    );
    assert.match(data.myOrders[0].placedAt, /^\d{4}-\d{2}-\d{2}T/);
  });

  test("a guest has no order history", async () => {
    const { errors } = await graphql(makeApp({ tokenSecret }), "{ myOrders { id } }");
    assert.equal(errors[0].message, "Sign in to see your orders");
  });
});
