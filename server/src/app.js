// The server's request handler, separate from main.js so tests can call it directly.
import { createYoga } from "graphql-yoga";
import { makeSchema } from "./schema.js";
import { verifyToken } from "./tokens.js";

// tokenSecret signs and checks members' tokens; it comes from the environment, never from the code.
export function makeApp({ tokenSecret }) {
  return createYoga({
    schema: makeSchema({ tokenSecret }),
    graphqlEndpoint: "/graphql",
    landingPage: false,
    logging: false,
    // Each request's member, from the header "Authorization: Bearer <token>"; null for guests.
    context: ({ request }) => {
      const header = request.headers.get("authorization") ?? "";
      const token = header.startsWith("Bearer ") ? header.slice("Bearer ".length) : "";
      return { memberId: token ? verifyToken(token, tokenSecret) : null };
    },
  });
}
