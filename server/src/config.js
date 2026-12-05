// Remote configuration: feature flags, and the oldest app version that may still order.
// They come from environment variables where the server runs, so changing one needs a restart
// of the server, not a new app.
export function loadConfig(env = process.env) {
  return {
    flags: {
      // A kill switch: FLAG_SAVED_BASKET=off makes apps start with an empty basket.
      savedBasket: env.FLAG_SAVED_BASKET !== "off",
    },
    // Apps older than this show "Update required". 0.0.0: every version may order.
    minimumAppVersion: env.MINIMUM_APP_VERSION ?? "0.0.0",
  };
}
