// Start the server: http://localhost:4000/graphql (PORT changes the port).
// The log is JSON lines on standard output: one per request, and one per error an app reports.
// TOKEN_SECRET signs members' tokens. It must be set: a server with a known secret would let anyone forge a token.
import { createServer } from "node:http";
import { makeApp } from "./app.js";
import { loadConfig } from "./config.js";

const tokenSecret = process.env.TOKEN_SECRET;
if (!tokenSecret || tokenSecret.length < 32) {
  console.error("Set TOKEN_SECRET to a random value of at least 32 characters, for example:");
  console.error("  export TOKEN_SECRET=$(openssl rand -hex 32)");
  process.exit(1);
}

const port = Number(process.env.PORT ?? 4000);
const log = (entry) => console.log(JSON.stringify({ time: new Date().toISOString(), ...entry }));
createServer(makeApp({ tokenSecret, config: loadConfig(), log })).listen(port, () => {
  console.log(`Mina Coffee API on http://localhost:${port}/graphql`);
});
