// The GraphQL API: the menu, prices, and orders (kept in memory).
import { createSchema } from "graphql-yoga";
import { GraphQLError } from "graphql";
import { MENU } from "./menu.js";
import { MEMBER_DISCOUNT, unitPrice } from "./prices.js";
import { appVersionOf } from "./app-version.js";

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
    "Minutes until the order is ready: 3 per item. Added in server 1.1.0; old apps never ask for it."
    readyInMinutes: Int!
  }

  input OrderLineInput {
    itemId: ID!
    quantity: Int!
  }

  "A feature flag: the app shows the feature only when it is enabled."
  type Flag {
    name: String!
    enabled: Boolean!
  }

  "What the app asks for when it starts. Added in server 1.2.0."
  type AppConfig {
    flags: [Flag!]!
    "Apps older than this must be updated before they can order."
    minimumVersion: String!
  }

  type Query {
    appConfig: AppConfig!
    menu: [MenuItem!]!
    "The members' discount, in percent."
    memberDiscount: Int!
    price(itemId: ID!, member: Boolean!): Int!
    order(id: ID!): Order
  }

  type Mutation {
    placeOrder(customer: String!, member: Boolean!, lines: [OrderLineInput!]!): Order!
    "An error the app caught, written to the server's log."
    reportError(message: String!): Boolean!
  }
`;

function findItem(id) {
  const item = MENU.find((i) => i.id === id);
  if (!item) throw new GraphQLError(`No menu item "${id}"`);
  return item;
}

export function makeSchema({ config, log }) {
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
        menu: () => MENU,
        memberDiscount: () => Math.round(MEMBER_DISCOUNT * 100),
        price: (_, { itemId, member }) => unitPrice(findItem(itemId).price, member),
        order: (_, { id }) => orders.get(id) ?? null,
      },
      Mutation: {
        reportError: (_, { message }, { request }) => {
          log({ type: "app-error", app: appVersionOf(request), message });
          return true;
        },
        placeOrder: (_, { customer, member, lines }) => {
          if (lines.length === 0) throw new GraphQLError("An order needs at least one item");
          const orderLines = lines.map(({ itemId, quantity }) => {
            if (quantity < 1) throw new GraphQLError("Quantity must be at least 1");
            const item = findItem(itemId);
            return { item, quantity, price: unitPrice(item.price, member) * quantity };
          });
          const order = {
            id: `ORD-${next++}`,
            customer,
            member,
            lines: orderLines,
            total: orderLines.reduce((sum, line) => sum + line.price, 0),
            readyInMinutes: 3 * orderLines.reduce((sum, line) => sum + line.quantity, 0),
          };
          orders.set(order.id, order);
          return order;
        },
      },
    },
  });
}
