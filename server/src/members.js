// The shop's members. The server keeps only a salted hash of each PIN, never the PIN itself.
import { scryptSync, timingSafeEqual } from "node:crypto";

export const MEMBERS = [
  {
    id: "M-001",
    name: "Dara",
    phone: "012345678",
    // PIN 2468, for the book's examples
    pinHash:
      "90c5eede85593c3b416e757c1320d020:72b2c2b2fb41642a893f221fb393fa6e12dcdb29f0c135f0da07b4310d0889f9",
  },
  {
    id: "M-002",
    name: "Sophea",
    phone: "098765432",
    // PIN 1357
    pinHash:
      "23124a8959b5734103be49139347b168:1230363489fc8469e4e9e63c2509371aec215b2f1fe1c5450b926093e9134195",
  },
];

// "salt:hash", both in hex. scrypt is slow on purpose, so guessing PINs from a stolen list is slow too.
export function hashPin(pin, salt) {
  return `${salt}:${scryptSync(pin, salt, 32).toString("hex")}`;
}

// The member with this phone number and PIN, or null.
export function findMember(phone, pin) {
  const member = MEMBERS.find((m) => m.phone === phone);
  if (!member) return null;
  const [salt] = member.pinHash.split(":");
  const given = Buffer.from(hashPin(pin, salt));
  const stored = Buffer.from(member.pinHash);
  return given.length === stored.length && timingSafeEqual(given, stored) ? member : null;
}
