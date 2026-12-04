// Release health from the server's log: requests and errors per app version.
// Usage: node tools/versions.js --max-error-rate 2 < server.log
// Exits with 1 when a version's error rate (in percent) is above the limit.
import { createInterface } from "node:readline";
import { parseArgs } from "node:util";

export function summarize(lines) {
  const versions = new Map();
  for (const line of lines) {
    if (!line.startsWith("{")) continue; // the start-up message is not JSON
    const entry = JSON.parse(line);
    const v = versions.get(entry.app) ?? { requests: 0, errors: 0 };
    if (entry.type === "request") {
      v.requests += 1;
      if (!entry.ok) v.errors += 1;
    }
    if (entry.type === "app-error") v.errors += 1;
    versions.set(entry.app, v);
  }
  return [...versions]
    .map(([app, v]) => ({ app, ...v, errorRate: v.requests ? (100 * v.errors) / v.requests : 0 }))
    .sort((a, b) => b.requests - a.requests);
}

if (import.meta.main) {
  const { values } = parseArgs({
    options: { "max-error-rate": { type: "string", default: "100" } },
  });
  const limit = Number(values["max-error-rate"]);
  const lines = [];
  for await (const line of createInterface({ input: process.stdin })) lines.push(line);
  const rows = summarize(lines);
  console.table(
    rows.map((r) => ({ ...r, errorRate: `${r.errorRate.toFixed(1)}%` })),
    ["app", "requests", "errors", "errorRate"],
  );
  const bad = rows.filter((r) => r.errorRate > limit);
  for (const r of bad)
    console.error(`App ${r.app}: ${r.errorRate.toFixed(1)}% errors (limit ${limit}%)`);
  process.exitCode = bad.length ? 1 : 0;
}
