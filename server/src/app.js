// The server's request handler, separate from main.js so tests can call it directly.
import { createYoga } from "graphql-yoga";
import { appVersionOf } from "./app-version.js";
import { loadConfig } from "./config.js";
import { makeSchema } from "./schema.js";
import { verifyToken } from "./tokens.js";

// One log entry per request: which app version asked, and whether it got an error.
function requestLog(log) {
  return {
    onResultProcess({ request, result }) {
      const error = Array.isArray(result) ? undefined : result.errors?.[0]?.message;
      log({ type: "request", app: appVersionOf(request), ok: !error, ...(error && { error }) });
    },
  };
}

// tokenSecret signs and checks members' tokens; it comes from the environment, never from the code.
// config holds the flags (config.js); log receives one object per request and per app error.
export function makeApp({ tokenSecret, config = loadConfig({}), log = () => {} }) {
  return createYoga({
    schema: makeSchema({ tokenSecret, config, log }),
    graphqlEndpoint: "/graphql",
    landingPage: false,
    logging: false,
    plugins: [requestLog(log)],
    // Each request's member, from the header "Authorization: Bearer <token>"; null for guests.
    context: ({ request }) => {
      const header = request.headers.get("authorization") ?? "";
      const token = header.startsWith("Bearer ") ? header.slice("Bearer ".length) : "";
      return { memberId: token ? verifyToken(token, tokenSecret) : null };
    },
  });
}
