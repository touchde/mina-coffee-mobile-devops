// The app sends its version in this header; apps older than 0.4.0 do not.
export function appVersionOf(request) {
  return request.headers.get("x-app-version") ?? "unknown";
}
