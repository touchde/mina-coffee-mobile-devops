#!/usr/bin/env bash
# Runs the integration test on the connected emulator. Retries once, and only when the test
# never started because Flutter's debug service failed to start on the emulator (a machine
# problem seen in CI); a failing test is never retried.
set -uo pipefail

run() {
  flutter test integration_test --flavor dev --dart-define-from-file=config/dev.json 2>&1 | tee "$1"
}

run first-try.log && exit 0
if grep --quiet "Failed to start Dart Development Service" first-try.log; then
  echo "::warning::The Dart Development Service did not start; trying once more."
  run second-try.log
  exit $?
fi
exit 1
