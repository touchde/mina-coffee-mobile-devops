// Release health from the server's log: for each app version, how many of its requests failed.
// A new version that fails far more often than the others is the signal to act.

// A version is unhealthy when more than this share of its requests failed...
export const MAX_FAILED = 0.05;
// ...counted only once it has made this many requests, so one early failure is not an alarm.
export const MIN_REQUESTS = 5;

// log: the server's log as text, one JSON object per line (other lines are skipped).
export function releaseHealth(log) {
  const versions = new Map();
  for (const line of log.split("\n")) {
    if (!line.startsWith("{")) continue;
    const entry = JSON.parse(line);
    const counts = versions.get(entry.app) ?? { requests: 0, failed: 0, appErrors: 0 };
    if (entry.type === "request") {
      counts.requests += 1;
      if (!entry.ok) counts.failed += 1;
    }
    if (entry.type === "app-error") counts.appErrors += 1;
    versions.set(entry.app, counts);
  }
  return [...versions].map(([app, counts]) => ({
    app,
    ...counts,
    healthy: counts.requests < MIN_REQUESTS || counts.failed / counts.requests <= MAX_FAILED,
  }));
}
