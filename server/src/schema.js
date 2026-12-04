// The GraphQL API: the menu, prices, and orders (kept in memory).
import { createSchema } from "graphql-yoga";
import { GraphQLError } from "graphql";
import { MENU } from "./menu.js";
import { MEMBER_DISCOUNT, unitPrice } from "./prices.js";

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
  }

  input OrderLineInput {
    itemId: ID!
    quantity: Int!
  }

  type Query {
    menu: [MenuItem!]!
    "The members' discount, in percent."
    memberDiscount: Int!
    price(itemId: ID!, member: Boolean!): Int!
    order(id: ID!): Order
    "A customer's orders, newest first."
    orders(customer: String!): [Order!]!
  }

  type Mutation {
    placeOrder(customer: String!, member: Boolean!, lines: [OrderLineInput!]!): Order!
  }
`;

function findItem(id) {
  const item = MENU.find((i) => i.id === id);
  if (!item) throw new GraphQLError(`No menu item "${id}"`);
  return item;
}

export function makeSchema() {
  const orders = new Map();
  let next = 1001;

  return createSchema({
    typeDefs,
    resolvers: {
      Query: {
        menu: () => MENU,
        memberDiscount: () => Math.round(MEMBER_DISCOUNT * 100),
        price: (_, { itemId, member }) => unitPrice(findItem(itemId).price, member),
        order: (_, { id }) => orders.get(id) ?? null,
        orders: (_, { customer }) =>
          [...orders.values()].filter((order) => order.customer === customer).reverse(),
      },
      Mutation: {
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
            placedAt: new Date().toISOString(),
          };
          orders.set(order.id, order);
          return order;
        },
      },
    },
  });
}
