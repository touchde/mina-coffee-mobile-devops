// Prints the release health of each app version from a server log on standard input:
//   docker logs mina-server | npm run --silent health
// Exits with 1 when a version is unhealthy, so a script or a scheduled job can act on it.
import { text } from "node:stream/consumers";
import { MAX_FAILED, releaseHealth } from "../src/health.js";

const rows = releaseHealth(await text(process.stdin));
console.log("app version     requests  failed  app errors");
for (const row of rows) {
  const verdict = row.healthy ? "" : `  over ${MAX_FAILED * 100}% failed`;
  console.log(
    `${row.app.padEnd(14)}${String(row.requests).padStart(9)}${String(row.failed).padStart(8)}` +
      `${String(row.appErrors).padStart(12)}${verdict}`,
  );
}
process.exitCode = rows.every((row) => row.healthy) ? 0 : 1;
