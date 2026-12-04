// Remote configuration: feature flags and the oldest app version the server still serves.
// They come from environment variables, so they change with a restart of the server,
// without a new app.
export function loadConfig(env = process.env) {
  return {
    flags: {
      readyTime: env.FLAG_READY_TIME !== "off", // a kill switch: "off" hides the ready time
    },
    minimumAppVersion: env.MINIMUM_APP_VERSION ?? "0.4.0",
  };
}
