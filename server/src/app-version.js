// The app sends its version, such as "0.4.0 (52)", in this header. Apps older than 0.4.0 do not.
export function appVersionOf(request) {
  return request.headers.get("x-app-version") ?? "unknown";
}
