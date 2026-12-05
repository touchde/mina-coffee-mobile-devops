// Signed tokens: who the member is and when the token expires, with a signature made from the
// server's secret. Anyone can read a token, but without the secret nobody can change or forge one.
import { createHmac, timingSafeEqual } from "node:crypto";

const DAY = 24 * 60 * 60; // seconds

function signature(body, secret) {
  return createHmac("sha256", secret).update(body).digest("base64url");
}

export function signToken(memberId, secret, now = Date.now()) {
  const payload = { sub: memberId, exp: Math.floor(now / 1000) + 30 * DAY };
  const body = Buffer.from(JSON.stringify(payload)).toString("base64url");
  return `${body}.${signature(body, secret)}`;
}

// The member ID in a valid token; null when the token was changed, signed with another secret, or expired.
export function verifyToken(token, secret, now = Date.now()) {
  const [body, given] = token.split(".");
  if (!body || !given) return null;
  const expected = Buffer.from(signature(body, secret));
  if (Buffer.from(given).length !== expected.length) return null;
  if (!timingSafeEqual(Buffer.from(given), expected)) return null;
  const payload = JSON.parse(Buffer.from(body, "base64url").toString());
  return payload.exp > now / 1000 ? payload.sub : null;
}
