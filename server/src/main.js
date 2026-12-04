// Start the server: http://localhost:4000/graphql (PORT changes the port).
// Logs are JSON lines on standard output, one per request and one per app error.
import { createServer } from "node:http";
import { makeApp } from "./app.js";
import { loadConfig } from "./config.js";

const port = Number(process.env.PORT ?? 4000);
const log = (entry) => console.log(JSON.stringify({ time: new Date().toISOString(), ...entry }));
createServer(makeApp({ config: loadConfig(), log })).listen(port, () => {
  console.log(`Mina Coffee API on http://localhost:${port}/graphql`);
});
