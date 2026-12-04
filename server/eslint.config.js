// ESLint: the recommended rules for JavaScript, with Node.js's globals.
import js from "@eslint/js";
import globals from "globals";

export default [
  js.configs.recommended,
  { languageOptions: { globals: globals.node } },
  { ignores: ["coverage/", "reports/"] },
];
