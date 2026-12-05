#!/usr/bin/env bash
# Runs the integration test on the connected emulator. When the test never started because
# the emulator went offline ("Failed to start Dart Development Service", a machine problem
# seen in CI), it leaves the file emulator-lost, so the workflow can start a new emulator and
# run the test again. A failing test is never retried.
set -uo pipefail

flutter test integration_test --flavor dev --dart-define-from-file=config/dev.json 2>&1 | tee test.log
status=${PIPESTATUS[0]}
if [ "$status" -ne 0 ] && grep --quiet "Failed to start Dart Development Service" test.log; then
  echo "::warning::The emulator went offline before the test started."
  touch emulator-lost
fi
exit "$status"
