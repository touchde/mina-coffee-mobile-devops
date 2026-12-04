// The server's request handler, separate from main.js so tests can call it directly.
import { createYoga } from "graphql-yoga";
import { appVersionOf } from "./app-version.js";
import { loadConfig } from "./config.js";
import { makeSchema } from "./schema.js";

// One log line per request: which app version asked, and whether it got errors.
function requestLog(log) {
  return {
    onResultProcess({ request, result }) {
      const errors = Array.isArray(result) ? 0 : (result.errors?.length ?? 0);
      log({ type: "request", app: appVersionOf(request), ok: errors === 0 });
    },
  };
}

export function makeApp({ config = loadConfig({}), log = () => {} } = {}) {
  return createYoga({
    schema: makeSchema({ config, log }),
    graphqlEndpoint: "/graphql",
    landingPage: false,
    logging: false,
    plugins: [requestLog(log)],
  });
}
