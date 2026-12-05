// The GraphQL API: the menu, prices, and orders (kept in memory).
import { createSchema } from "graphql-yoga";
import { GraphQLError } from "graphql";
import { MENU } from "./menu.js";
import { MEMBER_DISCOUNT, unitPrice } from "./prices.js";
import { MEMBERS, findMember } from "./members.js";
import { signToken } from "./tokens.js";
import { appVersionOf } from "./app-version.js";
// The version release-please wrote into package.json, such as "1.5.0".
import packageJson from "../package.json" with { type: "json" };

const typeDefs = /* GraphQL */ `
  type MenuItem {
    id: ID!
    name: String!
    price: Int!
    category: String!
  }

  type OrderLine {
    item: MenuItem!
    quantity: Int!
    price: Int!
  }

  type Order {
    id: ID!
    customer: String!
    member: Boolean!
    lines: [OrderLine!]!
    total: Int!
    "When the order was placed, as an ISO 8601 time."
    placedAt: String!
    "Minutes until the order is ready: 3 per item. Added in server 1.2.0; older apps never ask for it."
    readyInMinutes: Int!
  }

  type Member {
    id: ID!
    name: String!
  }

  type SignIn {
    "Send it back as the header Authorization: Bearer <token>."
    token: String!
    member: Member!
  }

  input OrderLineInput {
    itemId: ID!
    quantity: Int!
  }

  type Flag {
    name: String!
    enabled: Boolean!
  }

  "What the app asks for when it starts. Added in server 1.3.0."
  type AppConfig {
    flags: [Flag!]!
    "Apps older than this version must be updated before they can order."
    minimumVersion: String!
  }

  type Query {
    appConfig: AppConfig!
    "This server's version, such as 1.5.0: for the app's About dialog and for support. Added in server 1.5.0."
    serverVersion: String!
    menu: [MenuItem!]!
    "The members' discount, in percent."
    memberDiscount: Int!
    price(itemId: ID!, member: Boolean!): Int!
    order(id: ID!): Order
    "The signed-in member; null for a guest."
    me: Member
    "The signed-in member's orders, newest first."
    myOrders: [Order!]!
  }

  type Mutation {
    signIn(phone: String!, pin: String!): SignIn!
    "A signed-in member's order gets the member discount; a guest's does not."
    placeOrder(lines: [OrderLineInput!]!): Order!
    "An error the app caught, written to the server's log with the app's version."
    reportError(message: String!): Boolean!
  }
`;

function findItem(id) {
  const item = MENU.find((i) => i.id === id);
  if (!item) throw new GraphQLError(`No menu item "${id}"`);
  return item;
}

// The member with this ID, or null.
function memberById(id) {
  return MEMBERS.find((m) => m.id === id) ?? null;
}

export function makeSchema({ tokenSecret, config, log }) {
  const orders = new Map();
  let next = 1001;

  return createSchema({
    typeDefs,
    resolvers: {
      Query: {
        appConfig: () => ({
          flags: Object.entries(config.flags).map(([name, enabled]) => ({ name, enabled })),
          minimumVersion: config.minimumAppVersion,
        }),
        serverVersion: () => packageJson.version,
        menu: () => MENU,
        memberDiscount: () => Math.round(MEMBER_DISCOUNT * 100),
        price: (_, { itemId, member }) => unitPrice(findItem(itemId).price, member),
        order: (_, { id }) => orders.get(id) ?? null,
        me: (_, __, { memberId }) => memberById(memberId),
        myOrders: (_, __, { memberId }) => {
          if (!memberById(memberId)) throw new GraphQLError("Sign in to see your orders");
          return [...orders.values()].filter((order) => order.memberId === memberId).reverse();
        },
      },
      Mutation: {
        reportError: (_, { message }, { request }) => {
          log({ type: "app-error", app: appVersionOf(request), message });
          return true;
        },
        signIn: (_, { phone, pin }) => {
          const member = findMember(phone, pin);
          if (!member) throw new GraphQLError("Wrong phone number or PIN");
          return { token: signToken(member.id, tokenSecret), member };
        },
        placeOrder: (_, { lines }, { memberId }) => {
          const signedIn = memberById(memberId);
          const member = signedIn !== null;
          if (lines.length === 0) throw new GraphQLError("An order needs at least one item");
          const orderLines = lines.map(({ itemId, quantity }) => {
            if (quantity < 1) throw new GraphQLError("Quantity must be at least 1");
            const item = findItem(itemId);
            return { item, quantity, price: unitPrice(item.price, member) * quantity };
          });
          const order = {
            id: `ORD-${next++}`,
            customer: signedIn?.name ?? "Guest",
            memberId: signedIn?.id ?? null,
            member,
            lines: orderLines,
            total: orderLines.reduce((sum, line) => sum + line.price, 0),
            placedAt: new Date().toISOString(),
            readyInMinutes: 3 * lines.reduce((sum, line) => sum + line.quantity, 0),
          };
          orders.set(order.id, order);
          return order;
        },
      },
    },
  });
}
